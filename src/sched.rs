use crate::cpu::*;
use crate::gba::{Gba, CYCLES_PER_LINE, FRAME_CYCLES, HDRAW_CYCLES};

/// Extra cycles the reference emulator spends dispatching an IRQ.
pub const IRQ_DISPATCH_DELAY: u32 = 16;
/// The reference raises the hblank IF bit slightly after the hblank flag.
pub const HBLANK_IRQ_DELAY: u64 = 8;

impl Gba {
    pub fn run_frame(&mut self) {
        self.frame_done = false;
        let mut guard: u64 = 0;
        while !self.frame_done {
            self.step();
            guard += 1;
            if guard > 30_000_000 {
                break;
            }
        }
    }

    #[inline]
    pub fn step(&mut self) {
        self.pending_cycles = 0;
        if self.dma_active {
            self.run_dma();
        } else {
            self.flush_delayed_irq();
            if self.cpu.halted {
                if self.ie & self.iff != 0 {
                    self.cpu.halted = false;
                }
            }
            if self.cpu.halted {
                let n = self.cycles_to_next_event();
                self.tick(n);
            } else {
                self.check_irq();
                self.cpu_step();
            }
        }
        self.acc += self.pending_cycles;
        if self.acc >= self.deadline {
            self.flush();
        }
    }

    /// Apply everything that has happened so far, including the cycles the
    /// instruction being executed has already spent: an IO access has to see
    /// the machine as it is at that point in the instruction, not as it was
    /// when the instruction started.
    pub fn flush_now(&mut self) {
        self.acc += self.pending_cycles;
        self.pending_cycles = 0;
        self.flush();
    }

    /// Apply the accumulated cycles to the PPU, timers and APU.
    pub fn flush(&mut self) {
        let c = self.acc;
        self.acc = 0;
        if c > 0 {
            self.sync(c);
        }
        self.deadline = self.next_deadline();
    }

    /// Cycles the CPU may run before some observable event is due.
    fn next_deadline(&self) -> u32 {
        let mut n = if !self.hblank_flagged {
            HDRAW_CYCLES.saturating_sub(self.ppu_cyc)
        } else {
            CYCLES_PER_LINE.saturating_sub(self.ppu_cyc)
        };
        let frame_left = FRAME_CYCLES.saturating_sub(self.frame_ctr);
        if frame_left < n {
            n = frame_left;
        }
        let aud = self.apu.cycles_to_next_sample();
        if aud < n {
            n = aud;
        }
        if self.timers_on {
            for i in 0..4 {
                let t = &self.timers[i];
                if !t.enabled || (i > 0 && t.control & 4 != 0) {
                    continue;
                }
                let period = (0x10000u32 - t.counter as u32) * t.prescaler;
                let remaining = period.saturating_sub(t.sub) + t.start_delay;
                if remaining < n {
                    n = remaining;
                }
                let fperiod = (0x10000u32 - t.fcounter as u32) * t.prescaler;
                let fremaining = fperiod.saturating_sub(t.fsub);
                if fremaining < n {
                    n = fremaining;
                }
            }
        }
        n.max(1)
    }

    fn cycles_to_next_event(&self) -> u32 {
        let mut n = if !self.hblank_flagged {
            HDRAW_CYCLES.saturating_sub(self.ppu_cyc)
        } else {
            CYCLES_PER_LINE.saturating_sub(self.ppu_cyc)
        };
        if n == 0 {
            n = 1;
        }
        for i in 0..4 {
            let t = &self.timers[i];
            if !t.enabled {
                continue;
            }
            if i > 0 && t.control & 4 != 0 {
                continue;
            }
            let remaining = (0x10000u32 - t.counter as u32) * t.prescaler - t.sub;
            if remaining < n {
                n = remaining.max(1);
            }
        }
        n.min(1232)
    }

    #[inline]
    pub fn sync(&mut self, c: u32) {
        // Split the window at audio sample boundaries so that FIFO pops driven
        // by timer overflows land on the correct side of each sample.
        let mut rem = c;
        while rem > 0 {
            let chunk = rem.min(self.apu.cycles_to_next_sample());
            let before = self.apu.sample_index;
            self.step_timers(chunk);
            self.apu.step(chunk);
            if self.apu.dbg_aud != 0
                && self.apu.sample_index != before
                && self.apu.sample_index >= self.apu.dbg_aud
                && self.apu.sample_index <= self.apu.dbg_aud + 24
            {
                eprintln!(
                    "sample {} at cyc={} cur={}",
                    self.apu.sample_index, self.cycles, self.apu.fifo[0].cur
                );
            }
            self.step_ppu(chunk);
            self.frame_ctr += chunk;
            if self.frame_ctr >= FRAME_CYCLES {
                self.frame_ctr -= FRAME_CYCLES;
                self.frame_done = true;
                // The host reads the frame slightly before the beam reaches the
                // end of the last visible line; finish that line first.
                let vc = self.ppu.vcount;
                if vc < 160 && self.ppu_line_x < 240 {
                    self.ppu.render_span(vc, self.ppu_line_x, 240);
                    self.ppu_line_x = 240;
                }
                self.ppu.present.copy_from_slice(&self.ppu.framebuffer);
            }
            rem -= chunk;
        }
    }

    #[inline]
    pub fn raise_irq(&mut self, bit: u16) {
        self.iff |= 1 << bit;
    }

    #[inline]
    pub fn raise_irq_delayed(&mut self, bit: u16, delay: u64) {
        if self.delayed_if == 0 {
            self.delayed_at = self.cycles + delay;
        }
        self.delayed_if |= 1 << bit;
    }

    #[inline]
    fn flush_delayed_irq(&mut self) {
        if self.delayed_if != 0 && self.cycles >= self.delayed_at {
            self.iff |= self.delayed_if;
            self.delayed_if = 0;
        }
    }

    pub fn check_irq(&mut self) {
        if self.ime && (self.cpu.cpsr & FLAG_I) == 0 && (self.ie & self.iff) != 0 {
            let lr = self.cpu.r[15].wrapping_add(4);
            self.tick(IRQ_DISPATCH_DELAY);
            self.exception(0x18, MODE_IRQ, lr);
        }
    }

    pub fn exception(&mut self, vector: u32, mode: u32, lr: u32) {
        // pipeline refill at the vector address
        let a = self.access_time(vector, 4, false);
        let b = self.access_time(vector + 4, 4, true);
        self.tick(a + b);
        if vector == 0x08 {
            let n = if self.cpu.cpsr & FLAG_T != 0 {
                self.load8(lr.wrapping_sub(2)) as usize
            } else {
                self.load8(lr.wrapping_sub(4).wrapping_add(1)) as usize
            };
            self.swi_hist[n & 0xFF] += 1;
        }
        let old = self.cpu.cpsr;
        self.cpu.set_mode(mode);
        self.cpu.spsr = old;
        self.cpu.r[14] = lr;
        self.cpu.cpsr |= FLAG_I;
        self.cpu.cpsr &= !FLAG_T;
        self.cpu.r[15] = vector;
        self.cpu.next_seq = true;
        self.cpu.branched = true;
    }

    // ---------------- PPU timing ----------------

    fn step_ppu(&mut self, c: u32) {
        self.ppu_cyc += c;
        loop {
            if !self.hblank_flagged && self.ppu_cyc >= HDRAW_CYCLES {
                self.hblank_flagged = true;
                self.on_hblank();
                continue;
            }
            if self.ppu_cyc >= CYCLES_PER_LINE {
                self.ppu_cyc -= CYCLES_PER_LINE;
                self.hblank_flagged = false;
                self.on_line_end();
                continue;
            }
            break;
        }
    }

    fn on_hblank(&mut self) {
        let vc = self.ppu.vcount;
        if vc < 160 && self.ppu_line_x < 240 {
            self.ppu.render_span(vc, self.ppu_line_x, 240);
            self.ppu_line_x = 240;
        }
        self.ppu.dispstat |= 0x0002;
        if self.ppu.dispstat & 0x0010 != 0 {
            self.raise_irq_delayed(1, HBLANK_IRQ_DELAY);
        }
        if vc < 160 {
            self.dma_trigger(2);
        }
    }

    fn on_line_end(&mut self) {
        let prev = self.ppu.vcount;
        if prev < 160 {
            self.ppu.advance_affine();
            self.ppu.mos_bg_y[2] = self.ppu.mos_bg_y[2].wrapping_add(1);
            self.ppu.mos_bg_y[3] = self.ppu.mos_bg_y[3].wrapping_add(1);
        }
        let mut vc = prev + 1;
        if vc >= 228 {
            vc = 0;
        }

        self.ppu.vcount = vc;
        // nothing of the lag is carried over into the next line
        self.ppu.bgvofs_l = self.ppu.bgvofs;
        self.ppu.bgvofs_p = self.ppu.bgvofs;
        self.ppu.dispstat &= !0x0002;

        if vc >= 160 {
            self.ppu.reload_ref(0);
            self.ppu.reload_ref(1);
            self.ppu.mos_bg_y[2] = 0;
            self.ppu.mos_bg_y[3] = 0;
        }

        // vcount match
        let lyc = (self.ppu.dispstat >> 8) & 0xFF;
        if lyc == vc {
            self.ppu.dispstat |= 0x0004;
            if self.ppu.dispstat & 0x0020 != 0 {
                self.raise_irq(2);
            }
        } else {
            self.ppu.dispstat &= !0x0004;
        }

        if vc == 160 {
            // The reference latches the host's keys as V-Blank starts.
            if self.next_keys != self.keys {
                let k = self.next_keys as u32;
                self.set_keys(k);
            }
            self.ppu.dispstat |= 0x0001;
            if self.ppu.dispstat & 0x0008 != 0 {
                self.raise_irq(0);
            }
            self.dma_trigger(1);
        } else if vc == 227 {
            self.ppu.dispstat &= !0x0001;
        }

        self.ppu.update_window_v(vc);
        // Rendering follows the beam: the line is drawn in spans, so a register
        // write part-way through it only affects the pixels after it.
        self.ppu_line_x = 0;
        self.ppu.line_blank = false;
    }

    /// A write to memory the PPU reads has to land at the right pixel, so the
    /// part of the line the beam has already drawn is rendered first.
    #[inline]
    pub fn ppu_write_sync(&mut self) {
        if self.ppu_line_x < 240 && self.ppu.vcount < 160 {
            self.flush();
            self.ppu_catch_up();
        }
    }

    /// Draw the pixels of the current line that the beam has already passed.
    pub fn ppu_catch_up(&mut self) {
        if std::env::var("NOCATCH").is_ok() { return; }
        let vc = self.ppu.vcount;
        if vc >= 160 || self.ppu_line_x >= 240 {
            return;
        }
        // The reference fetches backgrounds in 8-pixel blocks, so a write only
        // takes effect from the start of the next block.
        let c = self.ppu_cyc.saturating_sub(crate::gba::PIXEL_OFFSET);
        let x = (((c / 32) * 8) as usize).min(240);
        // Even an empty span matters: it samples the state the whole line
        // depends on, such as forced blank.
        self.ppu.render_span(vc, self.ppu_line_x, x);
        self.ppu_line_x = x.max(self.ppu_line_x);
    }

    // ---------------- timers ----------------

    fn step_timers(&mut self, c: u32) {
        if !self.timers_on {
            return;
        }
        let mut cascade_overflows = 0u32;
        let mut fcascade_overflows = 0u32;
        for i in 0..4 {
            let enabled = self.timers[i].enabled;
            if !enabled {
                cascade_overflows = 0;
                continue;
            }
            let cascade = i > 0 && (self.timers[i].control & 4) != 0;
            let mut overflows = 0u32;
            let mut foverflows = 0u32;
            if cascade {
                if cascade_overflows > 0 {
                    overflows = self.timer_add(i, cascade_overflows);
                }
                if fcascade_overflows > 0 {
                    foverflows = self.ftimer_add(i, fcascade_overflows);
                }
            } else {
                let t = &mut self.timers[i];
                let mut cc = c;
                if t.start_delay > 0 {
                    let d = t.start_delay.min(cc);
                    t.start_delay -= d;
                    cc -= d;
                }
                if cc > 0 {
                    t.sub += cc;
                    let n = t.sub / t.prescaler;
                    t.sub %= t.prescaler;
                    if n > 0 {
                        overflows = self.timer_add(i, n);
                    }
                }
                let t = &mut self.timers[i];
                t.fsub += c;
                let fn_ = t.fsub / t.prescaler;
                t.fsub %= t.prescaler;
                if fn_ > 0 {
                    foverflows = self.ftimer_add(i, fn_);
                }
            }
            if overflows > 0 && self.timers[i].control & 0x40 != 0 {
                self.raise_irq_delayed(3 + i as u16, crate::gba::TIMER_IRQ_DELAY);
            }
            if foverflows > 0 {
                self.fifo_timer_overflow(i, foverflows);
            }
            cascade_overflows = overflows;
            fcascade_overflows = foverflows;
        }
    }

    fn timer_add(&mut self, i: usize, n: u32) -> u32 {
        let t = &mut self.timers[i];
        let total = t.counter as u32 + n;
        if total <= 0xFFFF {
            t.counter = total as u16;
            0
        } else {
            let period = 0x10000u32 - t.reload as u32;
            let over = total - 0x10000;
            let count = 1 + over / period;
            t.counter = (t.reload as u32 + (over % period)) as u16;
            count
        }
    }

    fn ftimer_add(&mut self, i: usize, n: u32) -> u32 {
        let t = &mut self.timers[i];
        let total = t.fcounter as u32 + n;
        if total <= 0xFFFF {
            t.fcounter = total as u16;
            0
        } else {
            let period = 0x10000u32 - t.reload as u32;
            let over = total - 0x10000;
            let count = 1 + over / period;
            t.fcounter = (t.reload as u32 + (over % period)) as u16;
            count
        }
    }

    fn fifo_timer_overflow(&mut self, timer: usize, times: u32) {
        if timer > 1 {
            return;
        }
        for fifo in 0..2usize {
            let sel = if fifo == 0 {
                (self.apu.soundcnt_h >> 10) & 1
            } else {
                (self.apu.soundcnt_h >> 14) & 1
            } as usize;
            if sel != timer {
                continue;
            }
            for _ in 0..times.min(4) {
                if self.apu.dbg_aud != 0
                    && fifo == 0
                    && self.apu.sample_index >= self.apu.dbg_aud
                    && self.apu.sample_index <= self.apu.dbg_aud + 24
                {
                    eprintln!("  pop at cyc={} (sample_idx {}) fifo{} count={} cur={} next={}", self.cycles, self.apu.sample_index, fifo, self.apu.fifo[fifo].count, self.apu.fifo[fifo].cur, self.apu.fifo[fifo].buf[self.apu.fifo[fifo].head]);
                }
                self.apu.fifo[fifo].pop();
                self.apu.dbg_pops += 1;
                if self.apu.fifo[fifo].cur != 0 { self.apu.dbg_nonzero += 1; }
            }
            // Calibrated against the reference: refilling at a half-empty FIFO
            // (<= 16) leaves one byte too many queued when a game restarts a
            // sound DMA.
            if self.apu.fifo[fifo].count <= self.fifo_threshold {
                self.fifo_dma_request(fifo);
            }
        }
    }

    pub fn fifo_dma_request(&mut self, fifo: usize) {
        let target = if fifo == 0 { 0x0400_00A0 } else { 0x0400_00A4 };
        for ch in 1..3usize {
            let d = self.dma[ch];
            if d.ctrl & 0x8000 == 0 {
                continue;
            }
            if (d.ctrl >> 12) & 3 != 3 {
                continue;
            }
            if d.dad != target {
                continue;
            }
            self.dma[ch].running = true;
            self.dma[ch].count = 4;
            self.dma_active = true;
        }
    }

    // ---------------- DMA ----------------

    pub fn dma_start(&mut self, ch: usize) {
        let src_mask = if ch == 0 { 0x07FF_FFFF } else { 0x0FFF_FFFF };
        let dst_mask = if ch == 3 { 0x0FFF_FFFF } else { 0x07FF_FFFF };
        let d = &mut self.dma[ch];
        d.src = d.sad & src_mask;
        d.dst = d.dad & dst_mask;
        let maxc: u32 = if ch == 3 { 0x10000 } else { 0x4000 };
        let mask = maxc - 1;
        d.count = if (d.cnt as u32 & mask) == 0 {
            maxc
        } else {
            d.cnt as u32 & mask
        };
        d.first = true;
        let timing = (d.ctrl >> 12) & 3;
        if timing == 0 {
            d.running = true;
            self.dma_active = true;
        } else if timing == 3 && (ch == 1 || ch == 2) {
            // A sound DMA that is (re-)enabled leaves the queued FIFO samples
            // alone; the reference does not prime or flush it here.
            let _ = d;
            if self.apu.dbg_aud != 0 {
                eprintln!("dma{} restart cyc={} sample={} fifo0={} fifo1={}", ch, self.cycles,
                    self.apu.sample_index, self.apu.fifo[0].count, self.apu.fifo[1].count);
            }
        }
    }

    pub fn dma_trigger(&mut self, timing: u16) {
        for ch in 0..4 {
            let d = self.dma[ch];
            if d.ctrl & 0x8000 == 0 {
                continue;
            }
            if (d.ctrl >> 12) & 3 != timing {
                continue;
            }
            if timing == 3 {
                continue; // handled separately
            }
            self.dma[ch].running = true;
            self.dma_active = true;
        }
    }

    fn run_dma(&mut self) {
        for ch in 0..4 {
            if self.dma[ch].running {
                self.do_dma(ch);
                break;
            }
        }
        self.dma_active = self.dma.iter().any(|d| d.running);
    }

    fn do_dma(&mut self, ch: usize) {
        let ctrl = self.dma[ch].ctrl;
        let timing = (ctrl >> 12) & 3;
        let fifo_mode = timing == 3 && (ch == 1 || ch == 2);
        let word = fifo_mode || (ctrl & 0x0400) != 0;
        let dst_ctl = (ctrl >> 5) & 3;
        let src_ctl = (ctrl >> 7) & 3;
        let size: u32 = if word { 4 } else { 2 };

        let count = self.dma[ch].count;
        let mut src = self.dma[ch].src;
        let mut dst = self.dma[ch].dst;

        // EEPROM infers its address width from the size of the DMA burst.
        if self.save.is_eeprom() {
            if (dst >> 24) == 0x0D {
                self.save.eeprom_set_dma_len(count, false);
            } else if (src >> 24) == 0x0D {
                self.save.eeprom_set_dma_len(count, true);
            }
        }

        self.tick(4);
        let mut seq = false;
        for _ in 0..count {
            if word {
                let v = self.read32(src, seq);
                self.write32(dst, v, seq);
                self.open_bus = v;
            } else {
                let v = self.read16(src, seq);
                self.write16(dst, v, seq);
                self.open_bus = (v as u32) | ((v as u32) << 16);
            }
            seq = true;
            match src_ctl {
                0 => src = src.wrapping_add(size),
                1 => src = src.wrapping_sub(size),
                _ => {}
            }
            if !fifo_mode {
                match dst_ctl {
                    0 | 3 => dst = dst.wrapping_add(size),
                    1 => dst = dst.wrapping_sub(size),
                    _ => {}
                }
            }
        }

        self.dma[ch].src = src;
        self.dma[ch].dst = dst;
        self.dma[ch].count = 0;
        self.dma[ch].running = false;

        if ctrl & 0x4000 != 0 {
            self.raise_irq(8 + ch as u16);
        }

        let repeat = ctrl & 0x0200 != 0;
        if repeat && timing != 0 {
            // reload count; reload dst if increment/reload mode
            let maxc: u32 = if ch == 3 { 0x10000 } else { 0x4000 };
            let mask = maxc - 1;
            let cnt = self.dma[ch].cnt as u32 & mask;
            self.dma[ch].count = if cnt == 0 { maxc } else { cnt };
            if dst_ctl == 3 {
                let dst_mask = if ch == 3 { 0x0FFF_FFFF } else { 0x07FF_FFFF };
                self.dma[ch].dst = self.dma[ch].dad & dst_mask;
            }
        } else {
            self.dma[ch].ctrl &= !0x8000;
        }
    }

    // ---------------- keys ----------------

    pub fn set_keys(&mut self, k: u32) {
        self.keys = (k & 0x3FF) as u16;
        if self.keycnt & 0x4000 != 0 {
            let mask = self.keycnt & 0x3FF;
            let pressed = self.keys & mask;
            let cond_and = self.keycnt & 0x8000 != 0;
            let hit = if cond_and {
                pressed == mask && mask != 0
            } else {
                pressed != 0
            };
            if hit {
                self.raise_irq(12);
            }
        }
    }
}
