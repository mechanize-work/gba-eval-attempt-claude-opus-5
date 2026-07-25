mod apu;
mod arm;
mod cpu;
mod gba;
mod io;
mod ppu;
mod save;
mod sched;
mod thumb;

use gba::Gba;

pub static BIOS_STUB: &[u8] = include_bytes!("../spec/gba_bios_stub.bin");

static mut SYS: Option<Box<Gba>> = None;
static mut AUDIO_DRAINED: bool = false;
/// Keys latched by the host; the reference applies them from the frame after
/// the call, so they are committed at the end of emu_run_frame.
static mut PENDING_KEYS: u32 = 0;

#[allow(static_mut_refs)]
fn sys() -> &'static mut Gba {
    unsafe {
        if SYS.is_none() {
            SYS = Some(Box::new(Gba::new()));
        }
        SYS.as_mut().unwrap()
    }
}

#[no_mangle]
pub extern "C" fn emu_init() -> i32 {
    let g = sys();
    let n = BIOS_STUB.len().min(g.bios.len());
    g.bios[..n].copy_from_slice(&BIOS_STUB[..n]);
    g.apu.buffer.reserve(1 << 18);
    g.reset();
    1
}

#[no_mangle]
pub extern "C" fn emu_rom_buffer() -> *mut u8 {
    let g = sys();
    g.rom.as_mut_ptr()
}

#[no_mangle]
pub extern "C" fn emu_load_rom(len: i32) -> i32 {
    if len <= 0 {
        return 0;
    }
    unsafe {
        PENDING_KEYS = 0;
    }
    let g = sys();
    let len = (len as usize).min(g.rom.len());
    g.rom_len = len;
    // ROM address mask: mirror to next power of two >= len (max 32MB)
    let mut m = 1usize;
    while m < len {
        m <<= 1;
    }
    g.rom_mask = (m.max(2) - 1).min(0x01FF_FFFF);
    let rom_copy_needed = {
        let rom = &g.rom[..len];
        let mut s = crate::save::Save::new();
        s.detect(rom);
        s
    };
    g.save = rom_copy_needed;
    g.reset();
    1
}

#[no_mangle]
pub extern "C" fn emu_reset() -> i32 {
    let g = sys();
    unsafe {
        PENDING_KEYS = 0;
    }
    g.reset();
    1
}

#[no_mangle]
pub extern "C" fn emu_set_keys(k: u32) {
    unsafe {
        PENDING_KEYS = k;
    }
}

#[no_mangle]
pub extern "C" fn emu_run_frame() {
    let g = sys();
    unsafe {
        if AUDIO_DRAINED {
            g.apu.buffer.clear();
            AUDIO_DRAINED = false;
        }
    }
    g.run_frame();
    // The keys the host sets for this frame are latched by the PPU at the next
    // V-Blank, which is a little way into the following frame's run.
    g.next_keys = unsafe { PENDING_KEYS } as u16 & 0x3FF;
}

#[no_mangle]
pub extern "C" fn emu_framebuffer() -> *mut u32 {
    let g = sys();
    g.ppu.present.as_mut_ptr()
}

#[no_mangle]
pub extern "C" fn emu_audio_buffer() -> *mut i16 {
    let g = sys();
    g.apu.buffer.as_mut_ptr()
}

#[no_mangle]
pub extern "C" fn emu_audio_samples() -> i32 {
    let g = sys();
    unsafe {
        AUDIO_DRAINED = true;
    }
    (g.apu.buffer.len() / 2) as i32
}

#[no_mangle]
pub extern "C" fn emu_audio_rate() -> i32 {
    let g = sys();
    g.apu.rate() as i32
}

/// A tiny built-in ROM (mode 3 fill driven by a vblank counter) used by
/// `emu_selftest` to sanity-check the whole pipeline inside the wasm sandbox.
pub const SELFTEST_ROM: [u32; 72] = [
    0xEA00002E, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000,
    0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000,
    0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000,
    0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000,
    0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000,
    0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000,
    0xE3A0D403, 0xE38DDC7F, 0xE3A00301, 0xE3A01B01, 0xE3811003, 0xE1C010B0, 0xE3A05000, 0xE1D010B6,
    0xE35100A1, 0x1AFFFFFC, 0xE2855001, 0xE3A01406, 0xE1A02005, 0xE3A03A01, 0xE0C120B2, 0xE2822007,
    0xE2533001, 0x1AFFFFFB, 0xE3A01405, 0xE1C150B2, 0xE1D010B6, 0xE35100A1, 0x0AFFFFFC, 0xEAFFFFEE,
];

/// Runs the built-in ROM for `frames` frames and returns a checksum of the
/// resulting framebuffer plus the audio sample count. Diagnostics only.
#[no_mangle]
pub extern "C" fn emu_selftest(frames: i32) -> i32 {
    emu_init();
    {
        let g = sys();
        for (i, w) in SELFTEST_ROM.iter().enumerate() {
            g.rom[i * 4..i * 4 + 4].copy_from_slice(&w.to_le_bytes());
        }
    }
    emu_load_rom((SELFTEST_ROM.len() * 4) as i32);
    let mut h: u32 = 0x811C_9DC5;
    for _ in 0..frames.max(0) {
        emu_run_frame();
        let g = sys();
        for p in g.ppu.present.iter() {
            h = (h ^ *p).wrapping_mul(0x0100_0193);
        }
        h = h.wrapping_add(emu_audio_samples() as u32);
    }
    h as i32
}

/// Safe wrappers used by the native test harness.
pub mod harness_api {
    use super::*;

    pub fn init() {
        emu_init();
    }
    pub fn rom_buffer() -> &'static mut [u8] {
        let g = sys();
        &mut g.rom[..]
    }
    pub fn load_rom(len: i32) -> i32 {
        emu_load_rom(len)
    }
    pub fn reset() {
        emu_reset();
    }
    pub fn set_keys(k: u32) {
        emu_set_keys(k);
    }
    pub fn run_frame() {
        emu_run_frame();
    }
    pub fn framebuffer() -> &'static [u32] {
        let g = sys();
        &g.ppu.present[..]
    }
    pub fn audio_buffer() -> &'static [i16] {
        let g = sys();
        let n = g.apu.buffer.len();
        unsafe { std::slice::from_raw_parts(g.apu.buffer.as_ptr(), n) }
    }
    pub fn audio_samples() -> i32 {
        emu_audio_samples()
    }
    pub fn audio_rate() -> i32 {
        emu_audio_rate()
    }
    pub fn state() -> &'static mut crate::gba::Gba {
        sys()
    }
}
