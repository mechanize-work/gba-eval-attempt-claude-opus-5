use crate::cpu::*;
use crate::gba::Gba;

impl Gba {
    #[inline(always)]
    pub fn set_reg(&mut self, n: usize, v: u32) {
        if n == 15 {
            self.cpu.branched = true;
            let thumb = self.cpu.cpsr & FLAG_T != 0;
            let target = if thumb { v & !1 } else { v & !3 };
            self.cpu.r[15] = target;
            self.branch_cost(target, thumb);
        } else {
            self.cpu.r[n] = v;
        }
    }

    #[inline(always)]
    pub fn branch_cost(&mut self, target: u32, thumb: bool) {
        let sz = if thumb { 2 } else { 4 };
        let a = self.access_time(target, sz, false);
        let b = self.access_time(target.wrapping_add(sz), sz, true);
        // A taken branch discards the gamepak prefetch buffer; the refill is a
        // direct cartridge access.
        self.pf_flush();
        self.tick_bus(target, a + b);
        self.cpu.next_seq = true;
    }

    pub fn cpu_step(&mut self) {
        if self.prof_on {
            let c = self.cycles + self.pending_cycles as u64;
            let pc = (self.cpu.r[15] & !0x3F) as usize;
            *self.prof.entry(pc as u32).or_insert(0) += c - self.prof_last;
            self.prof_last = c;
        }
        // The BIOS drives its prefetched opcode onto the bus, which is what
        // code outside the BIOS sees when it reads the BIOS region.
        let pc_now = self.cpu.r[15];
        let in_bios = pc_now < 0x4000;
        if in_bios {
            self.bios_last = crate::gba::rd32(&self.bios, (pc_now.wrapping_add(8) & 0x3FFC) as usize);
            self.was_in_bios = true;
        } else if self.was_in_bios {
            self.was_in_bios = false;
            if !self.booted {
                // The stub's boot tail differs from a real BIOS; hardware leaves
                // the last opcode of the real boot sequence on the bus.
                self.booted = true;
                self.bios_last = 0xE129_F000;
            }
        }
        if self.cpu.cpsr & FLAG_T != 0 {
            let pc = self.cpu.r[15] & !1;
            self.cpu.cur_pc = pc;
            let seq = self.cpu.next_seq;
            let op = self.code_fetch16(pc, seq);
            self.cpu.next_seq = true;
            self.open_bus = (op as u32) | ((op as u32) << 16);
            self.cpu.r[15] = pc.wrapping_add(4);
            self.cpu.branched = false;
            self.exec_thumb(op);
            if !self.cpu.branched {
                self.cpu.r[15] = pc.wrapping_add(2);
            }
        } else {
            let pc = self.cpu.r[15] & !3;
            self.cpu.cur_pc = pc;
            let seq = self.cpu.next_seq;
            let op = self.code_fetch32(pc, seq);
            self.cpu.next_seq = true;
            self.open_bus = op;
            self.cpu.r[15] = pc.wrapping_add(8);
            self.cpu.branched = false;
            self.exec_arm(op);
            if !self.cpu.branched {
                self.cpu.r[15] = pc.wrapping_add(4);
            }
        }
    }

    pub fn exec_arm(&mut self, op: u32) {
        let cond = op >> 28;
        if cond != 0xE && !self.cpu.cond(cond) {
            return;
        }
        let class = (op >> 25) & 7;
        match class {
            0 => {
                if (op & 0x0FFF_FFF0) == 0x012F_FF10 {
                    self.arm_bx(op);
                } else if (op & 0x0FC0_00F0) == 0x0000_0090 {
                    self.arm_mul(op);
                } else if (op & 0x0F80_00F0) == 0x0080_0090 {
                    self.arm_mull(op);
                } else if (op & 0x0FB0_0FF0) == 0x0100_0090 {
                    self.arm_swp(op);
                } else if (op & 0x0000_0090) == 0x0000_0090 && (op & 0x60) != 0 {
                    self.arm_halfword(op);
                } else if (op & 0x0D90_0000) == 0x0100_0000 {
                    self.arm_psr(op);
                } else {
                    self.arm_dataproc(op);
                }
            }
            1 => {
                if (op & 0x0D90_0000) == 0x0100_0000 {
                    self.arm_psr(op);
                } else {
                    self.arm_dataproc(op);
                }
            }
            2 | 3 => {
                if class == 3 && (op & 0x10) != 0 {
                    self.arm_undefined();
                } else {
                    self.arm_single_transfer(op);
                }
            }
            4 => self.arm_block_transfer(op),
            5 => self.arm_branch(op),
            6 => self.arm_undefined(),
            _ => {
                if op & 0x0F00_0000 == 0x0F00_0000 {
                    let lr = self.cpu.cur_pc.wrapping_add(4);
                    self.exception(0x08, MODE_SVC, lr);
                } else {
                    self.arm_undefined();
                }
            }
        }
    }

    fn arm_undefined(&mut self) {
        let lr = self.cpu.cur_pc.wrapping_add(4);
        self.exception(0x04, MODE_UND, lr);
    }

    fn arm_bx(&mut self, op: u32) {
        let rn = (op & 0xF) as usize;
        let v = self.cpu.r[rn];
        if v & 1 != 0 {
            self.cpu.cpsr |= FLAG_T;
            self.cpu.branched = true;
            self.cpu.r[15] = v & !1;
            self.branch_cost(v & !1, true);
        } else {
            self.cpu.cpsr &= !FLAG_T;
            self.cpu.branched = true;
            self.cpu.r[15] = v & !3;
            self.branch_cost(v & !3, false);
        }
    }

    fn arm_branch(&mut self, op: u32) {
        let link = op & (1 << 24) != 0;
        let off = (((op & 0x00FF_FFFF) << 8) as i32 >> 6) as u32;
        if link {
            self.cpu.r[14] = self.cpu.cur_pc.wrapping_add(4);
        }
        let target = self.cpu.r[15].wrapping_add(off);
        self.cpu.branched = true;
        self.cpu.r[15] = target & !3;
        self.branch_cost(target & !3, false);
    }

    #[inline]
    fn shift_val(&mut self, typ: u32, val: u32, amount: u32, imm: bool, carry: &mut bool) -> u32 {
        match typ {
            0 => {
                // LSL
                if amount == 0 {
                    val
                } else if amount < 32 {
                    *carry = (val >> (32 - amount)) & 1 != 0;
                    val << amount
                } else if amount == 32 {
                    *carry = val & 1 != 0;
                    0
                } else {
                    *carry = false;
                    0
                }
            }
            1 => {
                // LSR
                let a = if imm && amount == 0 { 32 } else { amount };
                if a == 0 {
                    val
                } else if a < 32 {
                    *carry = (val >> (a - 1)) & 1 != 0;
                    val >> a
                } else if a == 32 {
                    *carry = val >> 31 != 0;
                    0
                } else {
                    *carry = false;
                    0
                }
            }
            2 => {
                // ASR
                let a = if imm && amount == 0 { 32 } else { amount };
                if a == 0 {
                    val
                } else if a < 32 {
                    *carry = (val >> (a - 1)) & 1 != 0;
                    ((val as i32) >> a) as u32
                } else {
                    let s = val >> 31 != 0;
                    *carry = s;
                    if s {
                        0xFFFF_FFFF
                    } else {
                        0
                    }
                }
            }
            _ => {
                // ROR
                if imm && amount == 0 {
                    // RRX
                    let c = *carry as u32;
                    *carry = val & 1 != 0;
                    (val >> 1) | (c << 31)
                } else if amount == 0 {
                    val
                } else {
                    let a = amount & 31;
                    if a == 0 {
                        *carry = val >> 31 != 0;
                        val
                    } else {
                        *carry = (val >> (a - 1)) & 1 != 0;
                        val.rotate_right(a)
                    }
                }
            }
        }
    }

    fn arm_dataproc(&mut self, op: u32) {
        let imm = op & (1 << 25) != 0;
        let opcode = (op >> 21) & 0xF;
        let s = op & (1 << 20) != 0;
        let rn = ((op >> 16) & 0xF) as usize;
        let rd = ((op >> 12) & 0xF) as usize;
        let mut carry = self.cpu.cpsr & FLAG_C != 0;

        let mut rn_val = self.cpu.r[rn];
        let op2;
        if imm {
            let v = op & 0xFF;
            let rot = ((op >> 8) & 0xF) * 2;
            if rot == 0 {
                op2 = v;
            } else {
                let r = v.rotate_right(rot);
                carry = r >> 31 != 0;
                op2 = r;
            }
        } else {
            let rm = (op & 0xF) as usize;
            let typ = (op >> 5) & 3;
            let by_reg = op & (1 << 4) != 0;
            let mut rm_val = self.cpu.r[rm];
            if by_reg {
                self.idle(1);
                if rm == 15 {
                    rm_val = rm_val.wrapping_add(4);
                }
                if rn == 15 {
                    rn_val = rn_val.wrapping_add(4);
                }
                let rs = ((op >> 8) & 0xF) as usize;
                let amount = self.cpu.r[rs] & 0xFF;
                op2 = self.shift_val(typ, rm_val, amount, false, &mut carry);
            } else {
                let amount = (op >> 7) & 0x1F;
                op2 = self.shift_val(typ, rm_val, amount, true, &mut carry);
            }
        }

        let a = rn_val;
        let b = op2;
        let cin = (self.cpu.cpsr & FLAG_C != 0) as u32;
        let (result, write, set_flags_arith): (u32, bool, u8) = match opcode {
            0x0 => (a & b, true, 0),
            0x1 => (a ^ b, true, 0),
            0x2 => (a.wrapping_sub(b), true, 1),
            0x3 => (b.wrapping_sub(a), true, 2),
            0x4 => (a.wrapping_add(b), true, 3),
            0x5 => (a.wrapping_add(b).wrapping_add(cin), true, 4),
            0x6 => (a.wrapping_sub(b).wrapping_sub(1 - cin), true, 5),
            0x7 => (b.wrapping_sub(a).wrapping_sub(1 - cin), true, 6),
            0x8 => (a & b, false, 0),
            0x9 => (a ^ b, false, 0),
            0xA => (a.wrapping_sub(b), false, 1),
            0xB => (a.wrapping_add(b), false, 3),
            0xC => (a | b, true, 0),
            0xD => (b, true, 0),
            0xE => (a & !b, true, 0),
            _ => (!b, true, 0),
        };

        if s {
            if rd == 15 && write {
                // restore CPSR from SPSR
                if self.cpu.has_spsr() {
                    let sp = self.cpu.spsr;
                    let mode = sp & 0x1F;
                    self.cpu.set_mode(mode);
                    self.cpu.cpsr = sp;
                }
            } else {
                match set_flags_arith {
                    0 => {
                        self.cpu.set_nz(result);
                        self.cpu.set_c(carry);
                    }
                    1 | 5 => {
                        // SUB/SBC: a - b (- !c)
                        let bb = if set_flags_arith == 1 {
                            b as u64
                        } else {
                            b as u64 + (1 - cin) as u64
                        };
                        let c = (a as u64) >= bb;
                        let v = ((a ^ b) & (a ^ result)) >> 31 != 0;
                        self.cpu.set_nz(result);
                        self.cpu.set_c(c);
                        self.cpu.set_v(v);
                    }
                    2 | 6 => {
                        let aa = if set_flags_arith == 2 {
                            a as u64
                        } else {
                            a as u64 + (1 - cin) as u64
                        };
                        let c = (b as u64) >= aa;
                        let v = ((b ^ a) & (b ^ result)) >> 31 != 0;
                        self.cpu.set_nz(result);
                        self.cpu.set_c(c);
                        self.cpu.set_v(v);
                    }
                    3 => {
                        let t = a as u64 + b as u64;
                        self.cpu.set_nz(result);
                        self.cpu.set_c(t > 0xFFFF_FFFF);
                        self.cpu.set_v((!(a ^ b) & (a ^ result)) >> 31 != 0);
                    }
                    _ => {
                        let t = a as u64 + b as u64 + cin as u64;
                        self.cpu.set_nz(result);
                        self.cpu.set_c(t > 0xFFFF_FFFF);
                        self.cpu.set_v((!(a ^ b) & (a ^ result)) >> 31 != 0);
                    }
                }
            }
        }

        if write {
            self.set_reg(rd, result);
        }
    }

    fn arm_psr(&mut self, op: u32) {
        let spsr = op & (1 << 22) != 0;
        if op & (1 << 21) != 0 {
            // MSR
            let mut mask = 0u32;
            if op & (1 << 16) != 0 {
                mask |= 0x0000_00FF;
            }
            if op & (1 << 17) != 0 {
                mask |= 0x0000_FF00;
            }
            if op & (1 << 18) != 0 {
                mask |= 0x00FF_0000;
            }
            if op & (1 << 19) != 0 {
                mask |= 0xFF00_0000;
            }
            let val = if op & (1 << 25) != 0 {
                let v = op & 0xFF;
                let rot = ((op >> 8) & 0xF) * 2;
                v.rotate_right(rot)
            } else {
                self.cpu.r[(op & 0xF) as usize]
            };
            if spsr {
                if self.cpu.has_spsr() {
                    self.cpu.spsr = (self.cpu.spsr & !mask) | (val & mask);
                }
            } else {
                let mode = self.cpu.mode();
                let mut m = mask;
                if mode == MODE_USR {
                    m &= 0xFF00_0000;
                }
                let new = (self.cpu.cpsr & !m) | (val & m);
                if m & 0x1F != 0 {
                    let nm = new & 0x1F;
                    self.cpu.set_mode(nm);
                }
                self.cpu.cpsr = (self.cpu.cpsr & !m) | (val & m);
            }
        } else {
            // MRS
            let rd = ((op >> 12) & 0xF) as usize;
            let v = if spsr {
                if self.cpu.has_spsr() {
                    self.cpu.spsr
                } else {
                    self.cpu.cpsr
                }
            } else {
                self.cpu.cpsr
            };
            self.set_reg(rd, v);
        }
    }

    fn arm_mul(&mut self, op: u32) {
        let rd = ((op >> 16) & 0xF) as usize;
        let rn = ((op >> 12) & 0xF) as usize;
        let rs = ((op >> 8) & 0xF) as usize;
        let rm = (op & 0xF) as usize;
        let acc = op & (1 << 21) != 0;
        let s = op & (1 << 20) != 0;
        let a = self.cpu.r[rm];
        let b = self.cpu.r[rs];
        let mut res = a.wrapping_mul(b);
        self.idle(mul_cycles(b));
        if acc {
            res = res.wrapping_add(self.cpu.r[rn]);
            self.idle(1);
        }
        self.cpu.r[rd] = res;
        if s {
            self.cpu.set_nz(res);
            // ARM7TDMI leaves a "meaningless" carry after a multiply: it is the
            // carry out of the final Booth iteration, which for the 32-bit forms
            // depends only on the top two bits of Rs.
            self.cpu.cpsr = (self.cpu.cpsr & !FLAG_C)
                | if b >> 30 == 2 { FLAG_C } else { 0 };
        }
    }

    fn arm_mull(&mut self, op: u32) {
        let rdhi = ((op >> 16) & 0xF) as usize;
        let rdlo = ((op >> 12) & 0xF) as usize;
        let rs = ((op >> 8) & 0xF) as usize;
        let rm = (op & 0xF) as usize;
        let acc = op & (1 << 21) != 0;
        let s = op & (1 << 20) != 0;
        let signed = op & (1 << 22) != 0;
        let a = self.cpu.r[rm];
        let b = self.cpu.r[rs];
        self.idle(mul_cycles(b) + 1);
        let mut res: u64 = if signed {
            ((a as i32 as i64).wrapping_mul(b as i32 as i64)) as u64
        } else {
            (a as u64).wrapping_mul(b as u64)
        };
        if acc {
            let old = ((self.cpu.r[rdhi] as u64) << 32) | self.cpu.r[rdlo] as u64;
            res = res.wrapping_add(old);
            self.idle(1);
        }
        self.cpu.r[rdlo] = res as u32;
        self.cpu.r[rdhi] = (res >> 32) as u32;
        if s {
            self.cpu.cpsr = (self.cpu.cpsr & !(FLAG_N | FLAG_Z | FLAG_C))
                | if res >> 63 != 0 { FLAG_N } else { 0 }
                | if res == 0 { FLAG_Z } else { 0 };
        }
    }

    fn arm_swp(&mut self, op: u32) {
        let rn = ((op >> 16) & 0xF) as usize;
        let rd = ((op >> 12) & 0xF) as usize;
        let rm = (op & 0xF) as usize;
        let byte = op & (1 << 22) != 0;
        let addr = self.cpu.r[rn];
        let src = self.cpu.r[rm];
        if byte {
            let v = self.read8(addr, false);
            self.write8(addr, src as u8, false);
            self.set_reg(rd, v as u32);
        } else {
            let v = self.read32(addr, false);
            let v = v.rotate_right((addr & 3) * 8);
            self.write32(addr, src, false);
            self.set_reg(rd, v);
        }
        self.idle(1);
    }

    fn arm_halfword(&mut self, op: u32) {
        let p = op & (1 << 24) != 0;
        let u = op & (1 << 23) != 0;
        let i = op & (1 << 22) != 0;
        let w = op & (1 << 21) != 0;
        let l = op & (1 << 20) != 0;
        let rn = ((op >> 16) & 0xF) as usize;
        let rd = ((op >> 12) & 0xF) as usize;
        let sh = (op >> 5) & 3;

        let offset = if i {
            ((op >> 4) & 0xF0) | (op & 0xF)
        } else {
            self.cpu.r[(op & 0xF) as usize]
        };

        let base = self.cpu.r[rn];
        let addr = if p {
            if u {
                base.wrapping_add(offset)
            } else {
                base.wrapping_sub(offset)
            }
        } else {
            base
        };

        if l {
            let v = match sh {
                1 => {
                    let x = self.read16(addr, false) as u32;
                    if addr & 1 != 0 {
                        x.rotate_right(8)
                    } else {
                        x
                    }
                }
                2 => self.read8(addr, false) as i8 as i32 as u32,
                _ => {
                    if addr & 1 != 0 {
                        // LDRSH from an odd address behaves as LDRSB at that address.
                        (self.read16(addr, false) >> 8) as i8 as i32 as u32
                    } else {
                        self.read16(addr, false) as i16 as i32 as u32
                    }
                }
            };
            self.idle(1);
            if !p || w {
                let nb = if u {
                    base.wrapping_add(offset)
                } else {
                    base.wrapping_sub(offset)
                };
                if rn != rd {
                    self.set_reg(rn, nb);
                }
            }
            self.set_reg(rd, v);
        } else {
            let mut v = self.cpu.r[rd];
            if rd == 15 {
                v = v.wrapping_add(4);
            }
            self.write16(addr, v as u16, false);
            if !p || w {
                let nb = if u {
                    base.wrapping_add(offset)
                } else {
                    base.wrapping_sub(offset)
                };
                self.set_reg(rn, nb);
            }
        }
    }

    fn arm_single_transfer(&mut self, op: u32) {
        let i = op & (1 << 25) != 0;
        let p = op & (1 << 24) != 0;
        let u = op & (1 << 23) != 0;
        let b = op & (1 << 22) != 0;
        let w = op & (1 << 21) != 0;
        let l = op & (1 << 20) != 0;
        let rn = ((op >> 16) & 0xF) as usize;
        let rd = ((op >> 12) & 0xF) as usize;

        let offset = if i {
            let rm = (op & 0xF) as usize;
            let typ = (op >> 5) & 3;
            let amount = (op >> 7) & 0x1F;
            let mut carry = self.cpu.cpsr & FLAG_C != 0;
            let rmv = self.cpu.r[rm];
            self.shift_val(typ, rmv, amount, true, &mut carry)
        } else {
            op & 0xFFF
        };

        let base = self.cpu.r[rn];
        let addr = if p {
            if u {
                base.wrapping_add(offset)
            } else {
                base.wrapping_sub(offset)
            }
        } else {
            base
        };

        if l {
            let v = if b {
                self.read8(addr, false) as u32
            } else {
                let x = self.read32(addr, false);
                x.rotate_right((addr & 3) * 8)
            };
            self.idle(1);
            if !p || w {
                let nb = if u {
                    base.wrapping_add(offset)
                } else {
                    base.wrapping_sub(offset)
                };
                if rn != rd {
                    self.set_reg(rn, nb);
                }
            }
            self.set_reg(rd, v);
        } else {
            let mut v = self.cpu.r[rd];
            if rd == 15 {
                v = v.wrapping_add(4);
            }
            if b {
                self.write8(addr, v as u8, false);
            } else {
                self.write32(addr, v, false);
            }
            if !p || w {
                let nb = if u {
                    base.wrapping_add(offset)
                } else {
                    base.wrapping_sub(offset)
                };
                self.set_reg(rn, nb);
            }
        }
    }

    fn arm_block_transfer(&mut self, op: u32) {
        let p = op & (1 << 24) != 0;
        let u = op & (1 << 23) != 0;
        let s = op & (1 << 22) != 0;
        let w = op & (1 << 21) != 0;
        let l = op & (1 << 20) != 0;
        let rn = ((op >> 16) & 0xF) as usize;
        let mut list = op & 0xFFFF;

        let base = self.cpu.r[rn];
        let mut count = list.count_ones();
        let empty = count == 0;
        if empty {
            list = 0x8000;
            count = 16;
        }

        let size = count * 4;
        let start = if u {
            if p {
                base.wrapping_add(4)
            } else {
                base
            }
        } else if p {
            base.wrapping_sub(size)
        } else {
            base.wrapping_sub(size).wrapping_add(4)
        };
        let final_base = if u {
            base.wrapping_add(size)
        } else {
            base.wrapping_sub(size)
        };

        let user_bank = s && !(l && (list & 0x8000) != 0);
        let mut addr = start;
        let mut seq = false;

        if l {
            // writeback happens early on LDM
            if w {
                self.cpu.r[rn] = final_base;
            }
            for r in 0..16usize {
                if list & (1 << r) == 0 {
                    continue;
                }
                let v = self.read32(addr, seq);
                seq = true;
                if user_bank {
                    self.cpu.set_user_reg(r, v);
                } else if r == 15 {
                    if s {
                        if self.cpu.has_spsr() {
                            let sp = self.cpu.spsr;
                            let mode = sp & 0x1F;
                            self.cpu.set_mode(mode);
                            self.cpu.cpsr = sp;
                        }
                    }
                    self.set_reg(15, v);
                } else {
                    self.cpu.r[r] = v;
                }
                addr = addr.wrapping_add(4);
            }
            self.idle(1);
        } else {
            let first = list.trailing_zeros() as usize;
            for r in 0..16usize {
                if list & (1 << r) == 0 {
                    continue;
                }
                let v = if user_bank {
                    self.cpu.get_user_reg(r)
                } else if r == 15 {
                    self.cpu.r[15].wrapping_add(4)
                } else if r == rn && r != first && w {
                    final_base
                } else {
                    self.cpu.r[r]
                };
                self.write32(addr, v, seq);
                seq = true;
                addr = addr.wrapping_add(4);
            }
            if w {
                self.cpu.r[rn] = final_base;
            }
        }
    }
}

#[inline]
pub fn mul_cycles(b: u32) -> u32 {
    if b & 0xFFFF_FF00 == 0 || b & 0xFFFF_FF00 == 0xFFFF_FF00 {
        1
    } else if b & 0xFFFF_0000 == 0 || b & 0xFFFF_0000 == 0xFFFF_0000 {
        2
    } else if b & 0xFF00_0000 == 0 || b & 0xFF00_0000 == 0xFF00_0000 {
        3
    } else {
        4
    }
}
