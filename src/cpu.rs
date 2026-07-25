// ARM7TDMI CPU state.

pub const MODE_USR: u32 = 0x10;
pub const MODE_FIQ: u32 = 0x11;
pub const MODE_IRQ: u32 = 0x12;
pub const MODE_SVC: u32 = 0x13;
pub const MODE_ABT: u32 = 0x17;
pub const MODE_UND: u32 = 0x1B;
pub const MODE_SYS: u32 = 0x1F;

pub const FLAG_N: u32 = 1 << 31;
pub const FLAG_Z: u32 = 1 << 30;
pub const FLAG_C: u32 = 1 << 29;
pub const FLAG_V: u32 = 1 << 28;
pub const FLAG_I: u32 = 1 << 7;
pub const FLAG_F: u32 = 1 << 6;
pub const FLAG_T: u32 = 1 << 5;

#[derive(Clone)]
pub struct Cpu {
    pub r: [u32; 16],
    pub cpsr: u32,
    pub spsr: u32,

    // r8-r12 for non-FIQ modes (stashed while in FIQ)
    pub fiq_usr: [u32; 5],
    pub bank_fiq: [u32; 7], // r8..r14
    pub bank_usr: [u32; 2], // r13,r14
    pub bank_svc: [u32; 2],
    pub bank_abt: [u32; 2],
    pub bank_irq: [u32; 2],
    pub bank_und: [u32; 2],

    pub spsr_fiq: u32,
    pub spsr_svc: u32,
    pub spsr_abt: u32,
    pub spsr_irq: u32,
    pub spsr_und: u32,

    /// set when r15 is written by the current instruction
    pub branched: bool,
    pub halted: bool,
    /// next sequential fetch flag for the code bus
    pub next_seq: bool,
    /// address of the instruction currently executing
    pub cur_pc: u32,
}

impl Cpu {
    pub fn new() -> Self {
        Cpu {
            r: [0; 16],
            cpsr: MODE_SVC | FLAG_I | FLAG_F,
            spsr: 0,
            fiq_usr: [0; 5],
            bank_fiq: [0; 7],
            bank_usr: [0; 2],
            bank_svc: [0; 2],
            bank_abt: [0; 2],
            bank_irq: [0; 2],
            bank_und: [0; 2],
            spsr_fiq: 0,
            spsr_svc: 0,
            spsr_abt: 0,
            spsr_irq: 0,
            spsr_und: 0,
            branched: false,
            halted: false,
            next_seq: false,
            cur_pc: 0,
        }
    }

    #[inline(always)]
    pub fn mode(&self) -> u32 {
        self.cpsr & 0x1F
    }

    #[inline(always)]
    pub fn thumb(&self) -> bool {
        self.cpsr & FLAG_T != 0
    }

    pub fn set_mode(&mut self, new: u32) {
        let old = self.cpsr & 0x1F;
        self.cpsr = (self.cpsr & !0x1F) | new;
        if old == new {
            return;
        }
        self.switch_bank(old, new);
    }

    fn switch_bank(&mut self, old: u32, new: u32) {
        // Save old mode's banked registers
        match old {
            MODE_FIQ => {
                self.bank_fiq[0..5].copy_from_slice(&self.r[8..13]);
                self.bank_fiq[5] = self.r[13];
                self.bank_fiq[6] = self.r[14];
                self.spsr_fiq = self.spsr;
                self.r[8..13].copy_from_slice(&self.fiq_usr);
            }
            MODE_IRQ => {
                self.bank_irq = [self.r[13], self.r[14]];
                self.spsr_irq = self.spsr;
            }
            MODE_SVC => {
                self.bank_svc = [self.r[13], self.r[14]];
                self.spsr_svc = self.spsr;
            }
            MODE_ABT => {
                self.bank_abt = [self.r[13], self.r[14]];
                self.spsr_abt = self.spsr;
            }
            MODE_UND => {
                self.bank_und = [self.r[13], self.r[14]];
                self.spsr_und = self.spsr;
            }
            _ => {
                self.bank_usr = [self.r[13], self.r[14]];
            }
        }
        // Load new mode's banked registers
        match new {
            MODE_FIQ => {
                self.fiq_usr.copy_from_slice(&self.r[8..13]);
                self.r[8..13].copy_from_slice(&self.bank_fiq[0..5]);
                self.r[13] = self.bank_fiq[5];
                self.r[14] = self.bank_fiq[6];
                self.spsr = self.spsr_fiq;
            }
            MODE_IRQ => {
                self.r[13] = self.bank_irq[0];
                self.r[14] = self.bank_irq[1];
                self.spsr = self.spsr_irq;
            }
            MODE_SVC => {
                self.r[13] = self.bank_svc[0];
                self.r[14] = self.bank_svc[1];
                self.spsr = self.spsr_svc;
            }
            MODE_ABT => {
                self.r[13] = self.bank_abt[0];
                self.r[14] = self.bank_abt[1];
                self.spsr = self.spsr_abt;
            }
            MODE_UND => {
                self.r[13] = self.bank_und[0];
                self.r[14] = self.bank_und[1];
                self.spsr = self.spsr_und;
            }
            _ => {
                self.r[13] = self.bank_usr[0];
                self.r[14] = self.bank_usr[1];
            }
        }
    }

    /// Read a register as seen by the *user* bank (for LDM/STM with S bit).
    pub fn get_user_reg(&self, n: usize) -> u32 {
        let mode = self.mode();
        if mode == MODE_USR || mode == MODE_SYS {
            return self.r[n];
        }
        if mode == MODE_FIQ {
            if (8..13).contains(&n) {
                return self.fiq_usr[n - 8];
            }
        }
        if n == 13 {
            return self.bank_usr[0];
        }
        if n == 14 {
            return self.bank_usr[1];
        }
        self.r[n]
    }

    pub fn set_user_reg(&mut self, n: usize, v: u32) {
        let mode = self.mode();
        if mode == MODE_USR || mode == MODE_SYS {
            self.r[n] = v;
            return;
        }
        if mode == MODE_FIQ && (8..13).contains(&n) {
            self.fiq_usr[n - 8] = v;
            return;
        }
        if n == 13 {
            self.bank_usr[0] = v;
            return;
        }
        if n == 14 {
            self.bank_usr[1] = v;
            return;
        }
        self.r[n] = v;
    }

    #[inline(always)]
    pub fn has_spsr(&self) -> bool {
        let m = self.mode();
        m != MODE_USR && m != MODE_SYS
    }

    #[inline(always)]
    pub fn cond(&self, c: u32) -> bool {
        let f = self.cpsr;
        match c {
            0x0 => f & FLAG_Z != 0,
            0x1 => f & FLAG_Z == 0,
            0x2 => f & FLAG_C != 0,
            0x3 => f & FLAG_C == 0,
            0x4 => f & FLAG_N != 0,
            0x5 => f & FLAG_N == 0,
            0x6 => f & FLAG_V != 0,
            0x7 => f & FLAG_V == 0,
            0x8 => (f & FLAG_C != 0) && (f & FLAG_Z == 0),
            0x9 => (f & FLAG_C == 0) || (f & FLAG_Z != 0),
            0xA => ((f & FLAG_N != 0) as u8) == ((f & FLAG_V != 0) as u8),
            0xB => ((f & FLAG_N != 0) as u8) != ((f & FLAG_V != 0) as u8),
            0xC => (f & FLAG_Z == 0) && (((f & FLAG_N != 0) as u8) == ((f & FLAG_V != 0) as u8)),
            0xD => (f & FLAG_Z != 0) || (((f & FLAG_N != 0) as u8) != ((f & FLAG_V != 0) as u8)),
            _ => true,
        }
    }

    #[inline(always)]
    pub fn set_nz(&mut self, v: u32) {
        self.cpsr = (self.cpsr & !(FLAG_N | FLAG_Z))
            | (v & FLAG_N)
            | if v == 0 { FLAG_Z } else { 0 };
    }

    #[inline(always)]
    pub fn set_c(&mut self, c: bool) {
        if c {
            self.cpsr |= FLAG_C;
        } else {
            self.cpsr &= !FLAG_C;
        }
    }

    #[inline(always)]
    pub fn set_v(&mut self, v: bool) {
        if v {
            self.cpsr |= FLAG_V;
        } else {
            self.cpsr &= !FLAG_V;
        }
    }

    #[inline(always)]
    pub fn carry(&self) -> u32 {
        (self.cpsr >> 29) & 1
    }
}
