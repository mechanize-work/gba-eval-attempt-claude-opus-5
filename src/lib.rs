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
    g.reset();
    1
}

#[no_mangle]
pub extern "C" fn emu_set_keys(k: u32) {
    let g = sys();
    g.set_keys(k);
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
}

#[no_mangle]
pub extern "C" fn emu_framebuffer() -> *mut u32 {
    let g = sys();
    g.ppu.framebuffer.as_mut_ptr()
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
        &g.ppu.framebuffer[..]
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
