/// how far into an 8-pixel block the vertical scroll is read
const VOFS_SAMPLE: u32 = 4;

use crate::gba::Gba;

impl Gba {
    pub fn io_read8(&mut self, addr: u32) -> u8 {
        // IO registers expose the PPU/timer/APU state, so it has to be current.
        self.flush_now();
        let r = addr & 0xFFFF;
        if self.io_read_hist.len() == 0x400 {
            self.io_read_hist[(r as usize) & 0x3FF] += 1;
        }
        let reg = if r >= 0x800 { 0x800 | (r & 3) } else { r };
        match reg {
            0x000 => self.ppu.dispcnt as u8,
            0x001 => (self.ppu.dispcnt >> 8) as u8,
            0x002 => self.ppu.green_swap as u8,
            0x003 => (self.ppu.green_swap >> 8) as u8,
            0x004 => self.ppu.dispstat as u8,
            0x005 => (self.ppu.dispstat >> 8) as u8,
            0x006 => self.ppu.vcount as u8,
            0x007 => (self.ppu.vcount >> 8) as u8,
            0x008..=0x00F => {
                let i = ((reg - 0x008) / 2) as usize;
                if reg & 1 == 0 {
                    self.ppu.bgcnt[i] as u8
                } else {
                    (self.ppu.bgcnt[i] >> 8) as u8
                }
            }
            0x048 => self.ppu.winin as u8,
            0x049 => (self.ppu.winin >> 8) as u8,
            0x04A => self.ppu.winout as u8,
            0x04B => (self.ppu.winout >> 8) as u8,
            0x050 => self.ppu.bldcnt as u8,
            0x051 => (self.ppu.bldcnt >> 8) as u8,
            0x052 => self.ppu.bldalpha as u8,
            0x053 => (self.ppu.bldalpha >> 8) as u8,
            0x060..=0x0A7 => self.apu.read_reg(reg),
            0x0B0..=0x0DF => {
                let ch = ((reg - 0x0B0) / 12) as usize;
                let off = (reg - 0x0B0) % 12;
                if ch < 4 {
                    match off {
                        10 => self.dma[ch].ctrl as u8,
                        11 => (self.dma[ch].ctrl >> 8) as u8,
                        _ => 0,
                    }
                } else {
                    0
                }
            }
            0x100..=0x10F => {
                let ch = ((reg - 0x100) / 4) as usize;
                let off = (reg - 0x100) % 4;
                match off {
                    0 => self.timers[ch].counter as u8,
                    1 => (self.timers[ch].counter >> 8) as u8,
                    2 => self.timers[ch].control as u8,
                    _ => 0,
                }
            }
            0x120..=0x12F => 0,
            0x130 => (!self.keys & 0x3FF) as u8,
            0x131 => ((!self.keys & 0x3FF) >> 8) as u8,
            0x132 => self.keycnt as u8,
            0x133 => (self.keycnt >> 8) as u8,
            0x134 => 0x80,
            0x135 => 0,
            0x200 => self.ie as u8,
            0x201 => (self.ie >> 8) as u8,
            0x202 => self.iff as u8,
            0x203 => (self.iff >> 8) as u8,
            0x204 => self.waitcnt as u8,
            0x205 => (self.waitcnt >> 8) as u8,
            0x208 => self.ime as u8,
            0x209 => 0,
            0x300 => self.postflg,
            0x301 => 0,
            _ => 0,
        }
    }

    pub fn io_write16(&mut self, addr: u32, v: u16) {
        let r = addr & 0xFFFF;
        if self.iolog.0 <= self.cycles && self.cycles <= self.iolog.1 {
            eprintln!("IO {} {:03X}={:04X} pc={:06X} vc={}", self.cycles, r, v, self.cpu.cur_pc, self.ppu.vcount);
        }
        match r {
            0x0A0..=0x0A7 => {
                let ch = if r < 0x0A4 { 0 } else { 1 };
                self.apu.fifo[ch].push(v as u8 as i8);
                self.apu.fifo[ch].push((v >> 8) as u8 as i8);
                return;
            }
            _ => {}
        }
        self.io_write8(addr, v as u8);
        self.io_write8(addr + 1, (v >> 8) as u8);
    }

    pub fn io_write8(&mut self, addr: u32, v: u8) {
        // The write has to land at the right point in the PPU/timer/APU timeline.
        self.flush_now();
        if addr & 0xFFFF < 0x60 {
            self.ppu_catch_up();
        }
        let r = addr & 0xFFFF;
        if self.watch_addr != 0 && (addr | 1) == (self.watch_addr | 1) {
            let c = self.cycles;
            let pc = self.cpu.cur_pc;
            let vc = self.ppu.vcount as u32;
            self.watch_log.push((c, (pc & 0xFF_FFFF) | (vc << 24), v as u16));
            let px = self.ppu_cyc;
            self.watch_px.push(px);
        }
        let reg = if r >= 0x800 { 0x800 | (r & 3) } else { r };
        match reg {
            0x000 => self.ppu.dispcnt = (self.ppu.dispcnt & 0xFF00) | v as u16,
            0x001 => self.ppu.dispcnt = (self.ppu.dispcnt & 0x00FF) | ((v as u16) << 8),
            0x002 => self.ppu.green_swap = (self.ppu.green_swap & 0xFF00) | v as u16,
            0x003 => self.ppu.green_swap = (self.ppu.green_swap & 0x00FF) | ((v as u16) << 8),
            0x004 => {
                self.ppu.dispstat = (self.ppu.dispstat & 0xFF07) | (v as u16 & 0xF8);
            }
            0x005 => {
                self.ppu.dispstat = (self.ppu.dispstat & 0x00FF) | ((v as u16) << 8);
            }
            0x008..=0x00F => {
                let i = ((reg - 0x008) / 2) as usize;
                if reg & 1 == 0 {
                    self.ppu.bgcnt[i] = (self.ppu.bgcnt[i] & 0xFF00) | v as u16;
                } else {
                    self.ppu.bgcnt[i] = (self.ppu.bgcnt[i] & 0x00FF) | ((v as u16) << 8);
                }
            }
            0x010..=0x01F => {
                let i = ((reg - 0x010) / 4) as usize;
                let which = ((reg - 0x010) / 2) % 2;
                let hi = reg & 1 != 0;
                let t = if which == 0 {
                    &mut self.ppu.bghofs[i]
                } else {
                    &mut self.ppu.bgvofs[i]
                };
                if hi {
                    *t = (*t & 0x00FF) | (((v as u16) & 1) << 8);
                } else {
                    *t = (*t & 0xFF00) | v as u16;
                }
                // The vertical scroll for a block is read part-way into it, so
                // a write before that point still counts for the block the
                // beam is in; after it, the block keeps the old value.
                if which != 0 {
                    let c = self.ppu_cyc.wrapping_sub(crate::gba::PIXEL_OFFSET);
                    if self.ppu_cyc >= crate::gba::PIXEL_OFFSET && c % 32 < VOFS_SAMPLE {
                        self.ppu.bgvofs_l[i] = self.ppu.bgvofs[i];
                    }
                }
            }
            0x020..=0x03F => {
                let base = reg - 0x020;
                let bg = (base / 16) as usize;
                let off = base % 16;
                match off {
                    0 | 1 => {
                        let t = &mut self.ppu.bgpa[bg];
                        let mut x = *t as u16;
                        if off == 0 {
                            x = (x & 0xFF00) | v as u16;
                        } else {
                            x = (x & 0x00FF) | ((v as u16) << 8);
                        }
                        *t = x as i16;
                    }
                    2 | 3 => {
                        let t = &mut self.ppu.bgpb[bg];
                        let mut x = *t as u16;
                        if off == 2 {
                            x = (x & 0xFF00) | v as u16;
                        } else {
                            x = (x & 0x00FF) | ((v as u16) << 8);
                        }
                        *t = x as i16;
                    }
                    4 | 5 => {
                        let t = &mut self.ppu.bgpc[bg];
                        let mut x = *t as u16;
                        if off == 4 {
                            x = (x & 0xFF00) | v as u16;
                        } else {
                            x = (x & 0x00FF) | ((v as u16) << 8);
                        }
                        *t = x as i16;
                    }
                    6 | 7 => {
                        let t = &mut self.ppu.bgpd[bg];
                        let mut x = *t as u16;
                        if off == 6 {
                            x = (x & 0xFF00) | v as u16;
                        } else {
                            x = (x & 0x00FF) | ((v as u16) << 8);
                        }
                        *t = x as i16;
                    }
                    8..=11 => {
                        let sh = (off - 8) * 8;
                        let cur = self.ppu.bgx_ref[bg] as u32;
                        let nv = (cur & !(0xFFu32 << sh)) | ((v as u32) << sh);
                        self.ppu.bgx_ref[bg] = ((nv << 4) as i32) >> 4;
                        self.ppu.reload_ref(bg);
                    }
                    _ => {
                        let sh = (off - 12) * 8;
                        let cur = self.ppu.bgy_ref[bg] as u32;
                        let nv = (cur & !(0xFFu32 << sh)) | ((v as u32) << sh);
                        self.ppu.bgy_ref[bg] = ((nv << 4) as i32) >> 4;
                        self.ppu.reload_ref(bg);
                    }
                }
            }
            0x040..=0x043 => {
                let i = ((reg - 0x040) / 2) as usize;
                if reg & 1 == 0 {
                    self.ppu.win_h[i] = (self.ppu.win_h[i] & 0xFF00) | v as u16;
                } else {
                    self.ppu.win_h[i] = (self.ppu.win_h[i] & 0x00FF) | ((v as u16) << 8);
                }
            }
            0x044..=0x047 => {
                let i = ((reg - 0x044) / 2) as usize;
                if reg & 1 == 0 {
                    self.ppu.win_v[i] = (self.ppu.win_v[i] & 0xFF00) | v as u16;
                } else {
                    self.ppu.win_v[i] = (self.ppu.win_v[i] & 0x00FF) | ((v as u16) << 8);
                }
            }
            0x048 => self.ppu.winin = (self.ppu.winin & 0xFF00) | v as u16,
            0x049 => self.ppu.winin = (self.ppu.winin & 0x00FF) | ((v as u16) << 8),
            0x04A => self.ppu.winout = (self.ppu.winout & 0xFF00) | v as u16,
            0x04B => self.ppu.winout = (self.ppu.winout & 0x00FF) | ((v as u16) << 8),
            0x04C => self.ppu.mosaic = (self.ppu.mosaic & 0xFF00) | v as u16,
            0x04D => self.ppu.mosaic = (self.ppu.mosaic & 0x00FF) | ((v as u16) << 8),
            0x050 => self.ppu.bldcnt = (self.ppu.bldcnt & 0xFF00) | v as u16,
            0x051 => self.ppu.bldcnt = (self.ppu.bldcnt & 0x00FF) | ((v as u16) << 8),
            0x052 => self.ppu.bldalpha = (self.ppu.bldalpha & 0xFF00) | v as u16,
            0x053 => self.ppu.bldalpha = (self.ppu.bldalpha & 0x00FF) | ((v as u16) << 8),
            0x054 => self.ppu.bldy = (self.ppu.bldy & 0xFF00) | v as u16,
            0x055 => self.ppu.bldy = (self.ppu.bldy & 0x00FF) | ((v as u16) << 8),
            0x060..=0x09F => {
                self.apu.write_reg(reg, v);
                if reg == 0x83 {
                    // FIFO reset bits empty the queue, which immediately makes
                    // the sound DMA request a refill.
                    if v & 0x08 != 0 {
                        self.fifo_dma_request(0);
                    }
                    if v & 0x80 != 0 {
                        self.fifo_dma_request(1);
                    }
                }
            }
            0x0A0..=0x0A7 => {
                let ch = if reg < 0x0A4 { 0 } else { 1 };
                self.apu.fifo[ch].push(v as i8);
            }
            0x0B0..=0x0DF => {
                let ch = ((reg - 0x0B0) / 12) as usize;
                let off = (reg - 0x0B0) % 12;
                if ch >= 4 {
                    return;
                }
                match off {
                    0..=3 => {
                        let sh = off * 8;
                        let d = &mut self.dma[ch];
                        d.sad = (d.sad & !(0xFFu32 << sh)) | ((v as u32) << sh);
                    }
                    4..=7 => {
                        let sh = (off - 4) * 8;
                        let d = &mut self.dma[ch];
                        d.dad = (d.dad & !(0xFFu32 << sh)) | ((v as u32) << sh);
                    }
                    8 => {
                        let d = &mut self.dma[ch];
                        d.cnt = (d.cnt & 0xFF00) | v as u16;
                    }
                    9 => {
                        let d = &mut self.dma[ch];
                        d.cnt = (d.cnt & 0x00FF) | ((v as u16) << 8);
                    }
                    10 => {
                        let d = &mut self.dma[ch];
                        d.ctrl = (d.ctrl & 0xFF00) | v as u16;
                    }
                    _ => {
                        let old = self.dma[ch].ctrl;
                        let newc = (old & 0x00FF) | ((v as u16) << 8);
                        self.dma[ch].ctrl = newc;
                        if newc & 0x8000 != 0 && old & 0x8000 == 0 {
                            self.dma_start(ch);
                        } else if newc & 0x8000 == 0 {
                            self.dma[ch].running = false;
                        }
                    }
                }
            }
            0x100..=0x10F => {
                let ch = ((reg - 0x100) / 4) as usize;
                let off = (reg - 0x100) % 4;
                match off {
                    0 => {
                        let t = &mut self.timers[ch];
                        t.reload = (t.reload & 0xFF00) | v as u16;
                    }
                    1 => {
                        let t = &mut self.timers[ch];
                        t.reload = (t.reload & 0x00FF) | ((v as u16) << 8);
                    }
                    2 => {
                        let flead = self.fifo_lead;
                        let old = self.timers[ch].control;
                        let t = &mut self.timers[ch];
                        t.control = v as u16;
                        t.prescaler = match v & 3 {
                            0 => 1,
                            1 => 64,
                            2 => 256,
                            _ => 1024,
                        };
                        let en = v & 0x80 != 0;
                        if en && old & 0x80 == 0 {
                            t.counter = t.reload;
                            t.sub = 0;
                            t.start_delay = crate::gba::TIMER_START_DELAY;
                            // the FIFO-side copy starts a fixed lead ahead
                            t.fcounter = t.reload;
                            t.fsub = flead;
                        }
                        t.enabled = en;
                        self.timers_on = self.timers.iter().any(|t| t.enabled);
                    }
                    _ => {}
                }
            }
            0x132 => self.keycnt = (self.keycnt & 0xFF00) | v as u16,
            0x133 => self.keycnt = (self.keycnt & 0x00FF) | ((v as u16) << 8),
            0x200 => {
                self.ie = (self.ie & 0xFF00) | v as u16;
            }
            0x201 => {
                self.ie = (self.ie & 0x00FF) | ((v as u16) << 8);
            }
            0x202 => {
                self.iff &= !(v as u16);
            }
            0x203 => {
                self.iff &= !((v as u16) << 8);
            }
            0x204 => {
                self.waitcnt = (self.waitcnt & 0xFF00) | v as u16;
                self.update_waitstates();
            }
            0x205 => {
                self.waitcnt = (self.waitcnt & 0x00FF) | ((v as u16) << 8);
                self.update_waitstates();
            }
            0x208 => self.ime = v & 1 != 0,
            0x209 => {}
            0x300 => self.postflg = v & 1,
            0x301 => {
                if v & 0x80 == 0 {
                    self.cpu.halted = true;
                }
            }
            _ => {}
        }
    }
}
