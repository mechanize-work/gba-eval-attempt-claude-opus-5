use crate::apu::Apu;
use crate::cpu::*;
use crate::ppu::Ppu;
use crate::save::Save;

pub const CYCLES_PER_LINE: u32 = 1232;
pub const HDRAW_CYCLES: u32 = 1006;
/// Cycles from the start of a scanline to the first visible pixel.
pub const PIXEL_OFFSET: u32 = 12;
/// Cycles between the start of a data access and the bus cycle it uses, used to
/// line CPU accesses up with the PPU's own reads.
pub const VRAM_ACCESS_LEAD: u32 = 0;
/// Cycle of the scanline the PPU starts reading the frame buffer on.
pub const VRAM_FETCH_START: u32 = 36;
/// first cycle a text background reads character data in
pub const TEXT_FETCH_START: u32 = 33;
/// first cycle an affine background reads its map in
pub const AFF_FETCH_START: u32 = 35;
pub const PRERUN_FRAMES: u32 = 6;
pub const RESET_PPU_PHASE: u32 = 277164;
pub const FRAME_CYCLES: u32 = 280896;
pub const TIMER_START_DELAY: u32 = 2;
/// Cycles between a timer overflow and its IF bit becoming visible.
pub const TIMER_IRQ_DELAY: u64 = 0;
/// Frame boundary offset: chosen so the host-visible frame ends at the same
/// point the reference emulator uses (start of vblank, minus a small lead).
pub const FRAME_BOUNDARY_LEAD: u32 = 1024;
pub const FRAME_CTR_RESET: u32 = 80044 + FRAME_BOUNDARY_LEAD;

#[derive(Clone, Copy, Default)]
pub struct Timer {
    pub reload: u16,
    pub counter: u16,
    pub control: u16,
    pub enabled: bool,
    pub prescaler: u32,
    pub sub: u32,
    pub start_delay: u32,
    /// Sound FIFO pops run on their own copy of the counter, which the
    /// reference drives a fixed lead ahead of the interrupt-visible one.
    pub fcounter: u16,
    pub fsub: u32,
}

/// How far ahead of the timer the reference pops the sound FIFOs, in cycles.
pub const FIFO_LEAD: u32 = 4;

#[derive(Clone, Copy, Default)]
pub struct Dma {
    pub sad: u32,
    pub dad: u32,
    pub cnt: u16,
    pub ctrl: u16,
    pub src: u32,
    pub dst: u32,
    pub count: u32,
    pub running: bool,
    pub first: bool,
}

pub struct Gba {
    pub cpu: Cpu,
    pub ppu: Ppu,
    pub apu: Apu,
    pub bios: Box<[u8]>,
    pub ewram: Box<[u8]>,
    pub iwram: Box<[u8]>,
    pub rom: Box<[u8]>,
    pub rom_len: usize,
    pub rom_mask: usize,
    pub save: Save,

    pub cycles: u64,
    pub keys: u16, // active-high from ABI
    pub keycnt: u16,
    /// keys the host has set, applied when the PPU reaches V-Blank
    pub next_keys: u16,
    pub ie: u16,
    pub iff: u16,
    pub ime: bool,
    pub waitcnt: u16,
    pub postflg: u8,

    pub timers: [Timer; 4],
    pub dma: [Dma; 4],
    pub dma_active: bool,

    pub open_bus: u32,
    pub bios_last: u32,
    pub was_in_bios: bool,
    pub booted: bool,
    /// any timer enabled: lets the per-instruction timer step be skipped
    pub timers_on: bool,
    /// FIFO level at or below which a refill DMA is requested
    pub fifo_threshold: usize,
    /// how far ahead of the interrupt-visible timer the FIFO pops run
    pub fifo_lead: u32,
    /// how far into the current scanline the PPU has already rendered
    pub ppu_line_x: usize,
    /// cycles executed but not yet applied to the PPU/timers/APU
    pub acc: u32,
    /// how many accumulated cycles may pass before a sync is required
    pub deadline: u32,

    pub ppu_cyc: u32,
    /// cycles elapsed in the current output frame (independent of PPU lines)
    pub frame_ctr: u32,
    pub hblank_flagged: bool,
    pub frame_done: bool,

    // wait state tables indexed by addr>>24
    ws_n16: [u32; 16],
    ws_s16: [u32; 16],
    ws_n32: [u32; 16],
    ws_s32: [u32; 16],

    pub prefetch_enabled: bool,
    /// address of the next halfword the CPU would take from the prefetch buffer
    pub pf_head: u32,
    /// halfwords currently sitting in the buffer (max 8)
    pub pf_count: u32,
    /// cycles remaining on the halfword currently being fetched
    pub pf_countdown: u32,
    pub pf_active: bool,
    pub pending_cycles: u32,
    /// IRQs whose IF bit is raised a few cycles after the triggering event
    pub delayed_if: u16,
    pub delayed_at: u64,
    pub prerun_frames: u32,
    pub iolog: (u64, u64),
    pub prof_on: bool,
    pub prof: std::collections::HashMap<u32, u64>,
    pub prof_last: u64,
    pub watch_addr: u32,
    pub watch_log: Vec<(u64, u32, u16)>,
    pub watch_px: Vec<u32>,
    pub swi_hist: Vec<u32>,
    pub io_read_hist: Vec<u32>,
}

const REGION_CYCLES_16: [u32; 16] = [1, 1, 3, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1];
const REGION_CYCLES_32: [u32; 16] = [1, 1, 6, 1, 1, 2, 2, 1, 0, 0, 0, 0, 0, 0, 1, 1];

impl Gba {
    pub fn new() -> Self {
        let mut g = Gba {
            cpu: Cpu::new(),
            ppu: Ppu::new(),
            apu: Apu::new(),
            bios: vec![0u8; 16 * 1024].into_boxed_slice(),
            ewram: vec![0u8; 256 * 1024].into_boxed_slice(),
            iwram: vec![0u8; 32 * 1024].into_boxed_slice(),
            rom: vec![0u8; 32 * 1024 * 1024].into_boxed_slice(),
            rom_len: 0,
            rom_mask: 0x01FF_FFFF,
            save: Save::new(),
            cycles: 0,
            keys: 0,
            keycnt: 0,
            next_keys: 0,
            ie: 0,
            iff: 0,
            ime: false,
            waitcnt: 0,
            postflg: 0,
            timers: [Timer::default(); 4],
            dma: [Dma::default(); 4],
            dma_active: false,
            open_bus: 0,
            bios_last: 0xE129F000,
            was_in_bios: true,
            booted: false,
            timers_on: false,
            fifo_threshold: 14,
            fifo_lead: FIFO_LEAD,
            ppu_line_x: 0,
            acc: 0,
            deadline: 1,
            ppu_cyc: 0,
            frame_ctr: 0,
            hblank_flagged: false,
            frame_done: false,
            ws_n16: [1; 16],
            ws_s16: [1; 16],
            ws_n32: [1; 16],
            ws_s32: [1; 16],
            prefetch_enabled: false,
            pf_head: 0,
            pf_count: 0,
            pf_countdown: 0,
            pf_active: false,
            pending_cycles: 0,
            delayed_if: 0,
            delayed_at: 0,
            prerun_frames: PRERUN_FRAMES,
            iolog: (u64::MAX, 0),
            prof_on: false,
            prof: std::collections::HashMap::new(),
            prof_last: 0,
            watch_addr: 0,
            watch_log: Vec::new(),
            watch_px: Vec::new(),
            swi_hist: vec![0; 256],
            io_read_hist: Vec::new(),
        };
        g.update_waitstates();
        g
    }

    pub fn reset(&mut self) {
        self.cpu = Cpu::new();
        self.ppu.reset();
        self.apu.reset();
        for b in self.ewram.iter_mut() {
            *b = 0;
        }
        for b in self.iwram.iter_mut() {
            *b = 0;
        }
        self.cycles = 0;
        self.keycnt = 0;
        self.ie = 0;
        self.iff = 0;
        self.ime = false;
        self.waitcnt = 0;
        self.postflg = 0;
        self.timers = [Timer::default(); 4];
        for t in self.timers.iter_mut() {
            t.prescaler = 1;
        }
        self.dma = [Dma::default(); 4];
        self.dma_active = false;
        self.delayed_if = 0;
        self.delayed_at = 0;
        self.open_bus = 0;
        self.hblank_flagged = false;
        // The reference emulator powers on with the PPU near the end of the
        // frame rather than at scanline 0.
        self.ppu.vcount = (RESET_PPU_PHASE / CYCLES_PER_LINE) as u16;
        self.ppu_cyc = RESET_PPU_PHASE % CYCLES_PER_LINE;
        if self.ppu.vcount >= 160 && self.ppu.vcount < 227 {
            self.ppu.dispstat |= 0x0001;
        }
        if self.ppu_cyc >= HDRAW_CYCLES {
            self.hblank_flagged = true;
            self.ppu.dispstat |= 0x0002;
        }
        self.frame_ctr = FRAME_CTR_RESET;
        self.frame_done = false;
        self.pf_count = 0;
        self.pf_active = false;
        self.update_waitstates();
        self.save.reset();

        // Start executing the BIOS from 0
        self.cpu.r[15] = 0;
        self.cpu.cpsr = MODE_SVC | FLAG_I | FLAG_F;

        // The reference emulator advances 5 frames between power-on and the
        // first frame the host observes; match that so frame N lines up.
        if self.rom_len > 0 {
            for _ in 0..self.prerun_frames {
                self.run_frame();
            }
        }
    }

    pub fn update_waitstates(&mut self) {
        let w = self.waitcnt;
        let sram_w = [4u32, 3, 2, 8][(w & 3) as usize];
        let ws0n = [4u32, 3, 2, 8][((w >> 2) & 3) as usize];
        let ws0s = if (w >> 4) & 1 != 0 { 1 } else { 2 };
        let ws1n = [4u32, 3, 2, 8][((w >> 5) & 3) as usize];
        let ws1s = if (w >> 7) & 1 != 0 { 1 } else { 4 };
        let ws2n = [4u32, 3, 2, 8][((w >> 8) & 3) as usize];
        let ws2s = if (w >> 10) & 1 != 0 { 1 } else { 8 };
        self.prefetch_enabled = (w >> 14) & 1 != 0;

        for i in 0..16 {
            self.ws_n16[i] = REGION_CYCLES_16[i];
            self.ws_s16[i] = REGION_CYCLES_16[i];
            self.ws_n32[i] = REGION_CYCLES_32[i];
            self.ws_s32[i] = REGION_CYCLES_32[i];
        }
        let set = |t: &mut Gba, lo: usize, hi: usize, n: u32, s: u32| {
            for i in lo..=hi {
                t.ws_n16[i] = 1 + n;
                t.ws_s16[i] = 1 + s;
                t.ws_n32[i] = 2 + n + s;
                t.ws_s32[i] = 2 + s + s;
            }
        };
        set(self, 8, 9, ws0n, ws0s);
        set(self, 10, 11, ws1n, ws1s);
        set(self, 12, 13, ws2n, ws2s);
        self.ws_n16[14] = 1 + sram_w;
        self.ws_s16[14] = 1 + sram_w;
        self.ws_n32[14] = 1 + sram_w;
        self.ws_s32[14] = 1 + sram_w;
        self.ws_n16[15] = 1 + sram_w;
        self.ws_s16[15] = 1 + sram_w;
        self.ws_n32[15] = 1 + sram_w;
        self.ws_s32[15] = 1 + sram_w;
    }

    #[inline(always)]
    pub fn tick(&mut self, n: u32) {
        self.cycles += n as u64;
        self.pending_cycles += n;
        if self.pf_active {
            self.prefetch_run(n);
        }
    }

    /// Tick without letting the gamepak prefetch unit make progress: used for
    /// accesses that occupy the cartridge bus.
    #[inline(always)]
    fn tick_rom(&mut self, n: u32) {
        self.cycles += n as u64;
        self.pending_cycles += n;
    }

    fn prefetch_run(&mut self, cycles: u32) {
        let mut c = cycles;
        while c > 0 {
            if self.pf_count >= 8 {
                self.pf_active = false;
                return;
            }
            if self.pf_countdown > c {
                self.pf_countdown -= c;
                return;
            }
            c -= self.pf_countdown;
            self.pf_count += 1;
            let next = self.pf_head.wrapping_add(self.pf_count * 2);
            self.pf_countdown = self.ws_s16[(next >> 24) as usize & 0xF];
        }
    }

    #[inline(always)]
    pub fn pf_flush(&mut self) {
        self.pf_active = false;
        self.pf_count = 0;
        self.pf_head = 0xFFFF_FFFF;
    }

    /// Tick for an access at `addr`: the prefetcher only advances when the
    /// cartridge bus is free.
    #[inline(always)]
    pub fn tick_bus(&mut self, addr: u32, n: u32) {
        self.bus_tick(addr, n);
    }

    #[inline(always)]
    fn pf_restart(&mut self, addr: u32) {
        self.pf_head = addr;
        self.pf_count = 0;
        self.pf_countdown = self.ws_s16[(addr >> 24) as usize & 0xF];
        self.pf_active = true;
    }

    /// Instruction fetch of one halfword, honouring the prefetch buffer.
    pub fn code_fetch16(&mut self, addr: u32, seq: bool) -> u16 {
        let region = (addr >> 24) & 0xF;
        if !self.prefetch_enabled || !(8..=13).contains(&region) {
            self.pf_active = false;
            let t = self.access_time(addr, 2, seq);
            self.tick_rom(t);
            return self.load16(addr);
        }
        if self.pf_head == addr {
            if self.pf_count > 0 {
                self.pf_count -= 1;
                self.pf_head = addr.wrapping_add(2);
                self.pf_active = true;
                if self.pf_count == 0 {
                    self.pf_countdown = self.ws_s16[(self.pf_head >> 24) as usize & 0xF];
                }
                self.tick(1);
                return self.load16(addr);
            }
            if self.pf_active {
                let c = self.pf_countdown.max(1);
                self.tick_rom(c);
                self.pf_head = addr.wrapping_add(2);
                self.pf_countdown = self.ws_s16[(self.pf_head >> 24) as usize & 0xF];
                return self.load16(addr);
            }
        }
        let t = self.access_time(addr, 2, seq);
        self.tick_rom(t);
        self.pf_restart(addr.wrapping_add(2));
        self.load16(addr)
    }

    pub fn code_fetch32(&mut self, addr: u32, seq: bool) -> u32 {
        let region = (addr >> 24) & 0xF;
        if !self.prefetch_enabled || !(8..=13).contains(&region) {
            self.pf_active = false;
            let t = self.access_time(addr, 4, seq);
            self.tick_rom(t);
            return self.load32(addr);
        }
        let lo = self.code_fetch16(addr, seq) as u32;
        let hi = self.code_fetch16(addr.wrapping_add(2), true) as u32;
        lo | (hi << 16)
    }

    /// Internal (I) cycles: the bus is idle, so the next opcode fetch cannot be
    /// sequential.
    #[inline(always)]
    pub fn idle(&mut self, n: u32) {
        self.cycles += n as u64;
        self.pending_cycles += n;
        self.cpu.next_seq = false;
    }

    // ------------- memory access -------------

    #[inline(always)]
    pub fn access_time(&self, addr: u32, width: u32, seq: bool) -> u32 {
        let r = (addr >> 24) as usize & 0xF;
        match (width, seq) {
            (4, false) => self.ws_n32[r],
            (4, true) => self.ws_s32[r],
            (_, false) => self.ws_n16[r],
            (_, true) => self.ws_s16[r],
        }
    }

    pub fn read8(&mut self, addr: u32, seq: bool) -> u8 {
        let t = self.access_time(addr, 1, seq) + self.vram_conflict(addr, 1, true);
        self.bus_tick(addr, t);
        self.cpu.next_seq = false;
        self.load8(addr)
    }
    pub fn read16(&mut self, addr: u32, seq: bool) -> u16 {
        let t = self.access_time(addr, 2, seq) + self.vram_conflict(addr, 2, true);
        self.bus_tick(addr, t);
        self.cpu.next_seq = false;
        self.load16(addr & !1)
    }
    pub fn read32(&mut self, addr: u32, seq: bool) -> u32 {
        let t = self.access_time(addr, 4, seq) + self.vram_conflict(addr, 4, true);
        self.bus_tick(addr, t);
        self.cpu.next_seq = false;
        self.load32(addr & !3)
    }
    pub fn write8(&mut self, addr: u32, v: u8, seq: bool) {
        let t = self.access_time(addr, 1, seq) + self.vram_conflict(addr, 1, false);
        self.bus_tick(addr, t);
        self.cpu.next_seq = false;
        self.store8(addr, v);
    }
    pub fn write16(&mut self, addr: u32, v: u16, seq: bool) {
        let t = self.access_time(addr, 2, seq) + self.vram_conflict(addr, 2, false);
        self.bus_tick(addr, t);
        self.cpu.next_seq = false;
        self.store16(addr & !1, v);
    }
    pub fn write32(&mut self, addr: u32, v: u32, seq: bool) {
        let t = self.access_time(addr, 4, seq) + self.vram_conflict(addr, 4, false);
        self.bus_tick(addr, t);
        self.cpu.next_seq = false;
        self.store32(addr & !3, v);
    }

    /// Cycles in which the PPU is reading VRAM, as seen from `ppu_cyc`.
    ///
    /// In a bitmap mode it reads one halfword of the frame buffer every four
    /// cycles. A text background reads, per 8-pixel tile, two halfwords of
    /// character data (four for a 256-colour one) and one map entry; the tiles
    /// are 32 cycles apart, one background's reads are one cycle after the
    /// next's, and the pipeline runs a tile past the right edge. An affine
    /// background has no tile pipeline: it reads a map byte and a character
    /// byte for every pixel, so two backgrounds of it take the whole bus.
    fn vram_busy(&self, c: u32) -> bool {
        let d = self.ppu.dispcnt;
        let mode = d & 7;
        if mode >= 3 {
            return c >= VRAM_FETCH_START && c < HDRAW_CYCLES && c % 4 == 0;
        }
        for b in 0..4u32 {
            if d & (0x100 << b) == 0 {
                continue;
            }
            if (mode == 1 && b == 2) || (mode == 2 && b >= 2) {
                let t = c.wrapping_sub(AFF_FETCH_START + 2 * (b - 2));
                if t < 243 * 4 && t % 4 < 2 {
                    return true;
                }
            } else if mode != 2 {
                let t = c.wrapping_sub(TEXT_FETCH_START + b);
                if t < 31 * 32 {
                    let p = t % 32;
                    let wide = self.ppu.bgcnt[b as usize] & 0x80 != 0;
                    if p == 0 || p == 4 || p == 20 || (wide && (p == 12 || p == 28)) {
                        return true;
                    }
                }
            }
        }
        false
    }

    /// Data-side bus tick: gamepak accesses hold the cartridge bus, so the
    /// prefetch unit makes no progress (and its in-flight fetch restarts).
    #[inline(always)]
    /// A CPU access that lands on a cycle the PPU is reading VRAM in waits for
    /// it to let go, so the hold is the length of the run of busy cycles the
    /// access lands in; a 32-bit access takes two bus cycles and can be held
    /// twice.
    fn vram_conflict(&self, addr: u32, width: u32, load: bool) -> u32 {
        if (addr >> 24) & 0xF != 6 {
            return 0;
        }
        let mode = self.ppu.dispcnt & 7;
        if self.ppu.dispcnt & 0x0080 != 0 || self.ppu.vcount >= 160 {
            return 0;
        }
        // object character data is a bank of its own, which the background
        // fetches never touch
        let obj_base = if mode >= 3 { 0x14000 } else { 0x10000 };
        if vram_off(addr) >= obj_base {
            return 0;
        }
        let mut c = self.ppu_cyc + self.acc + self.pending_cycles;
        let dbg = self.watch_addr != 0 && (addr & 0x0FFF_FFF0) == (self.watch_addr & 0x0FFF_FFF0);
        if c >= CYCLES_PER_LINE {
            return 0;
        }
        let _ = load;
        let n = if width == 4 { 2 } else { 1 };
        let start = c;
        for _ in 0..n {
            while self.vram_busy(c) {
                c += 1;
            }
            c += 1;
        }
        if dbg {
            eprintln!("VC c={} w={} load={} vc={} stall={}", start, width, load, self.ppu.vcount, c - start - n);
        }
        c - start - n
    }

    #[inline(always)]
    fn bus_tick(&mut self, addr: u32, n: u32) {
        let region = (addr >> 24) & 0xF;
        if (8..=13).contains(&region) {
            self.tick_rom(n);
            if self.pf_active && self.pf_count < 8 {
                let next = self.pf_head.wrapping_add(self.pf_count * 2);
                self.pf_countdown = self.ws_s16[(next >> 24) as usize & 0xF];
            }
        } else {
            self.tick(n);
        }
    }

    pub fn load8(&mut self, addr: u32) -> u8 {
        let region = (addr >> 24) & 0xF;
        match region {
            0 => {
                if addr < 0x4000 {
                    if self.cpu.r[15] < 0x4000 {
                        self.bios[addr as usize]
                    } else {
                        (self.bios_last >> ((addr & 3) * 8)) as u8
                    }
                } else {
                    self.open_bus_byte(addr)
                }
            }
            2 => self.ewram[(addr as usize) & 0x3FFFF],
            3 => self.iwram[(addr as usize) & 0x7FFF],
            4 => self.io_read8(addr),
            5 => self.ppu.pram[(addr as usize) & 0x3FF],
            6 => self.ppu.vram[vram_off(addr)],
            7 => self.ppu.oam[(addr as usize) & 0x3FF],
            8..=13 => {
                if self.save.is_eeprom() && self.eeprom_region(addr) {
                    return self.save.eeprom_read_bit();
                }
                let off = (addr as usize) & 0x01FF_FFFF;
                if off < self.rom_len {
                    self.rom[off]
                } else {
                    let a = addr >> 1;
                    ((a >> ((addr & 1) * 8)) & 0xFF) as u8
                }
            }
            14 | 15 => self.save.read(addr),
            _ => self.open_bus_byte(addr),
        }
    }

    pub fn load16(&mut self, addr: u32) -> u16 {
        let region = (addr >> 24) & 0xF;
        match region {
            0 => {
                if addr < 0x4000 {
                    if self.cpu.r[15] < 0x4000 {
                        u16::from_le_bytes([self.bios[addr as usize], self.bios[addr as usize + 1]])
                    } else {
                        (self.bios_last >> ((addr & 2) * 8)) as u16
                    }
                } else {
                    self.open_bus_half(addr)
                }
            }
            2 => rd16(&self.ewram, (addr as usize) & 0x3FFFF),
            3 => rd16(&self.iwram, (addr as usize) & 0x7FFF),
            4 => {
                let lo = self.io_read8(addr) as u16;
                let hi = self.io_read8(addr + 1) as u16;
                lo | (hi << 8)
            }
            5 => rd16(&self.ppu.pram, (addr as usize) & 0x3FF),
            6 => rd16(&self.ppu.vram, vram_off(addr)),
            7 => rd16(&self.ppu.oam, (addr as usize) & 0x3FF),
            8..=13 => {
                if self.save.is_eeprom() && self.eeprom_region(addr) {
                    // The reference drives the unused upper bits high.
                    return 0xC000 | self.save.eeprom_read_bit() as u16;
                }
                let off = (addr as usize) & 0x01FF_FFFF;
                if off + 1 < self.rom_len {
                    rd16(&self.rom, off)
                } else {
                    ((addr >> 1) & 0xFFFF) as u16
                }
            }
            14 | 15 => {
                let b = self.save.read(addr) as u16;
                b | (b << 8)
            }
            _ => self.open_bus_half(addr),
        }
    }

    pub fn load32(&mut self, addr: u32) -> u32 {
        let region = (addr >> 24) & 0xF;
        match region {
            0 => {
                if addr < 0x4000 {
                    if self.cpu.r[15] < 0x4000 {
                        rd32(&self.bios, addr as usize)
                    } else {
                        self.bios_last
                    }
                } else {
                    self.open_bus_word()
                }
            }
            2 => rd32(&self.ewram, (addr as usize) & 0x3FFFF),
            3 => rd32(&self.iwram, (addr as usize) & 0x7FFF),
            4 => {
                let lo = self.load16(addr) as u32;
                let hi = self.load16(addr + 2) as u32;
                lo | (hi << 16)
            }
            5 => rd32(&self.ppu.pram, (addr as usize) & 0x3FF),
            6 => rd32(&self.ppu.vram, vram_off(addr)),
            7 => rd32(&self.ppu.oam, (addr as usize) & 0x3FF),
            8..=13 => {
                if self.save.is_eeprom() && self.eeprom_region(addr) {
                    let v = 0xC000 | self.save.eeprom_read_bit() as u32;
                    return v | (v << 16);
                }
                let off = (addr as usize) & 0x01FF_FFFF;
                if off + 3 < self.rom_len {
                    rd32(&self.rom, off)
                } else {
                    let a = addr >> 1;
                    (a & 0xFFFF) | (((a + 1) & 0xFFFF) << 16)
                }
            }
            14 | 15 => {
                let b = self.save.read(addr) as u32;
                b | (b << 8) | (b << 16) | (b << 24)
            }
            _ => self.open_bus_word(),
        }
    }

    fn open_bus_byte(&mut self, addr: u32) -> u8 {
        (self.open_bus_word() >> ((addr & 3) * 8)) as u8
    }
    fn open_bus_half(&mut self, addr: u32) -> u16 {
        (self.open_bus_word() >> ((addr & 2) * 8)) as u16
    }

    /// A read of unmapped memory sees whatever was last driven onto the bus,
    /// which for the CPU is the opcode prefetched two instructions ahead.
    pub fn open_bus_word(&mut self) -> u32 {
        if self.dma_active {
            return self.open_bus;
        }
        let pc = self.cpu.cur_pc;
        if self.cpu.cpsr & crate::cpu::FLAG_T != 0 {
            match (pc >> 24) & 0xF {
                0 | 7 => {
                    let (a, b) = if pc & 2 != 0 {
                        (pc.wrapping_add(2), pc.wrapping_add(4))
                    } else {
                        (pc.wrapping_add(4), pc.wrapping_add(6))
                    };
                    (self.peek16(a) as u32) | ((self.peek16(b) as u32) << 16)
                }
                _ => {
                    let v = self.peek16(pc.wrapping_add(4)) as u32;
                    v | (v << 16)
                }
            }
        } else {
            let lo = self.peek16(pc.wrapping_add(8)) as u32;
            let hi = self.peek16(pc.wrapping_add(10)) as u32;
            lo | (hi << 16)
        }
    }

    /// Side-effect free code read, used to reconstruct the prefetched opcode.
    fn peek16(&self, addr: u32) -> u16 {
        match (addr >> 24) & 0xF {
            0 => {
                if addr < 0x4000 {
                    rd16(&self.bios, addr as usize)
                } else {
                    self.open_bus as u16
                }
            }
            2 => rd16(&self.ewram, (addr as usize) & 0x3FFFF),
            3 => rd16(&self.iwram, (addr as usize) & 0x7FFF),
            5 => rd16(&self.ppu.pram, (addr as usize) & 0x3FF),
            6 => rd16(&self.ppu.vram, vram_off(addr)),
            7 => rd16(&self.ppu.oam, (addr as usize) & 0x3FF),
            8..=13 => {
                let off = (addr as usize) & 0x01FF_FFFF;
                if off + 1 < self.rom_len {
                    rd16(&self.rom, off)
                } else {
                    ((addr >> 1) & 0xFFFF) as u16
                }
            }
            _ => self.open_bus as u16,
        }
    }

    pub fn store8(&mut self, addr: u32, v: u8) {
        let region = (addr >> 24) & 0xF;
        if (5..=7).contains(&region) {
            self.ppu_write_sync();
        }
        match region {
            2 => self.ewram[(addr as usize) & 0x3FFFF] = v,
            3 => self.iwram[(addr as usize) & 0x7FFF] = v,
            4 => self.io_write8(addr, v),
            5 => {
                // 8-bit writes to PRAM write both bytes of the halfword
                let off = (addr as usize) & 0x3FE;
                self.ppu.pram[off] = v;
                self.ppu.pram[off + 1] = v;
            }
            6 => {
                let off = vram_off(addr) & !1;
                let limit = if (self.ppu.dispcnt & 7) >= 3 {
                    0x14000
                } else {
                    0x10000
                };
                if off < limit {
                    self.ppu.vram[off] = v;
                    self.ppu.vram[off + 1] = v;
                }
            }
            7 => { /* 8-bit writes to OAM ignored */ }
            8..=13 => {
                if self.save.is_eeprom() && self.eeprom_region(addr) {
                    self.save.eeprom_write_bit(v & 1);
                }
            }
            14 | 15 => self.save.write(addr, v),
            _ => {}
        }
    }

    pub fn store16(&mut self, addr: u32, v: u16) {
        let region = (addr >> 24) & 0xF;
        if (5..=7).contains(&region) {
            self.ppu_write_sync();
        }
        if self.watch_addr != 0 && (addr & 0x0FFF_FFFE) == (self.watch_addr & 0x0FFF_FFFE) && region == (self.watch_addr >> 24) & 0xF {
            let c = self.cycles;
            let pc = self.cpu.cur_pc;
            let vc = self.ppu.vcount as u32;
            self.watch_log.push((c, (pc & 0xFF_FFFF) | (vc << 24), v));
            let px = self.ppu_cyc + self.acc;
            self.watch_px.push(px);
        }
        match region {
            2 => wr16(&mut self.ewram, (addr as usize) & 0x3FFFF, v),
            3 => wr16(&mut self.iwram, (addr as usize) & 0x7FFF, v),
            4 => self.io_write16(addr, v),
            5 => wr16(&mut self.ppu.pram, (addr as usize) & 0x3FF, v),
            6 => wr16(&mut self.ppu.vram, vram_off(addr), v),
            7 => wr16(&mut self.ppu.oam, (addr as usize) & 0x3FF, v),
            8..=13 => {
                if self.save.is_eeprom() && self.eeprom_region(addr) {
                    self.save.eeprom_write_bit((v & 1) as u8);
                }
            }
            14 | 15 => self.save.write(addr, v as u8),
            _ => {}
        }
    }

    pub fn store32(&mut self, addr: u32, v: u32) {
        let region = (addr >> 24) & 0xF;
        if (5..=7).contains(&region) {
            self.ppu_write_sync();
        }
        if self.watch_addr != 0
            && (addr & 0x0FFF_FFFC) == (self.watch_addr & 0x0FFF_FFFC)
            && region == (self.watch_addr >> 24) & 0xF
        {
            let c = self.cycles;
            let pc = self.cpu.cur_pc;
            let vc = self.ppu.vcount as u32;
            self.watch_log.push((c, (pc & 0xFF_FFFF) | (vc << 24), v as u16));
            let px = self.ppu_cyc + self.acc;
            self.watch_px.push(px);
        }
        match region {
            2 => wr32(&mut self.ewram, (addr as usize) & 0x3FFFF, v),
            3 => wr32(&mut self.iwram, (addr as usize) & 0x7FFF, v),
            4 => {
                if (0x0400_00A0..0x0400_00A8).contains(&addr) {
                    let ch = if addr < 0x0400_00A4 { 0 } else { 1 };
                    for i in 0..4 {
                        self.apu.fifo[ch].push((v >> (i * 8)) as u8 as i8);
                    }
                    return;
                }
                self.io_write16(addr, v as u16);
                self.io_write16(addr + 2, (v >> 16) as u16);
            }
            5 => wr32(&mut self.ppu.pram, (addr as usize) & 0x3FF, v),
            6 => wr32(&mut self.ppu.vram, vram_off(addr), v),
            7 => wr32(&mut self.ppu.oam, (addr as usize) & 0x3FF, v),
            8..=13 => {
                if self.save.is_eeprom() && self.eeprom_region(addr) {
                    self.save.eeprom_write_bit((v & 1) as u8);
                }
            }
            14 | 15 => self.save.write(addr, v as u8),
            _ => {}
        }
    }

    fn eeprom_region(&self, addr: u32) -> bool {
        if addr >> 24 != 0x0D {
            return false;
        }
        // Carts larger than 16 MiB only decode EEPROM in the last 256 bytes so
        // that the ROM stays addressable.
        if self.rom_len > 16 * 1024 * 1024 {
            addr >= 0x0DFF_FF00
        } else {
            true
        }
    }
}

#[inline(always)]
pub fn vram_off(addr: u32) -> usize {
    let mut a = (addr as usize) & 0x1FFFF;
    if a >= 0x18000 {
        a -= 0x8000;
    }
    a
}

#[inline(always)]
fn rd16(m: &[u8], o: usize) -> u16 {
    u16::from_le_bytes([m[o], m[o + 1]])
}
#[inline(always)]
pub fn rd32(m: &[u8], o: usize) -> u32 {
    u32::from_le_bytes([m[o], m[o + 1], m[o + 2], m[o + 3]])
}
#[inline(always)]
fn wr16(m: &mut [u8], o: usize, v: u16) {
    m[o] = v as u8;
    m[o + 1] = (v >> 8) as u8;
}
#[inline(always)]
fn wr32(m: &mut [u8], o: usize, v: u32) {
    m[o] = v as u8;
    m[o + 1] = (v >> 8) as u8;
    m[o + 2] = (v >> 16) as u8;
    m[o + 3] = (v >> 24) as u8;
}
