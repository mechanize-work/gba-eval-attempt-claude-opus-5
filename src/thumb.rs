use crate::arm::mul_cycles;
use crate::cpu::*;
use crate::gba::Gba;

impl Gba {
    pub fn exec_thumb(&mut self, op: u16) {
        let o = op as u32;
        match o >> 13 {
            0b000 => {
                if (o >> 11) & 3 == 3 {
                    // add/sub
                    let i = o & (1 << 10) != 0;
                    let sub = o & (1 << 9) != 0;
                    let rn = ((o >> 6) & 7) as usize;
                    let rs = ((o >> 3) & 7) as usize;
                    let rd = (o & 7) as usize;
                    let a = self.cpu.r[rs];
                    let b = if i { rn as u32 } else { self.cpu.r[rn] };
                    let res = if sub {
                        let r = a.wrapping_sub(b);
                        self.cpu.set_c(a >= b);
                        self.cpu.set_v(((a ^ b) & (a ^ r)) >> 31 != 0);
                        r
                    } else {
                        let r = a.wrapping_add(b);
                        self.cpu.set_c((a as u64 + b as u64) > 0xFFFF_FFFF);
                        self.cpu.set_v((!(a ^ b) & (a ^ r)) >> 31 != 0);
                        r
                    };
                    self.cpu.set_nz(res);
                    self.cpu.r[rd] = res;
                } else {
                    let typ = (o >> 11) & 3;
                    let amount = (o >> 6) & 0x1F;
                    let rs = ((o >> 3) & 7) as usize;
                    let rd = (o & 7) as usize;
                    let mut carry = self.cpu.cpsr & FLAG_C != 0;
                    let v = self.cpu.r[rs];
                    let res = self.shift_val_pub(typ, v, amount, true, &mut carry);
                    self.cpu.set_nz(res);
                    self.cpu.set_c(carry);
                    self.cpu.r[rd] = res;
                }
            }
            0b001 => {
                let opc = (o >> 11) & 3;
                let rd = ((o >> 8) & 7) as usize;
                let imm = o & 0xFF;
                let a = self.cpu.r[rd];
                match opc {
                    0 => {
                        self.cpu.set_nz(imm);
                        self.cpu.r[rd] = imm;
                    }
                    1 => {
                        let r = a.wrapping_sub(imm);
                        self.cpu.set_nz(r);
                        self.cpu.set_c(a >= imm);
                        self.cpu.set_v(((a ^ imm) & (a ^ r)) >> 31 != 0);
                    }
                    2 => {
                        let r = a.wrapping_add(imm);
                        self.cpu.set_nz(r);
                        self.cpu.set_c((a as u64 + imm as u64) > 0xFFFF_FFFF);
                        self.cpu.set_v((!(a ^ imm) & (a ^ r)) >> 31 != 0);
                        self.cpu.r[rd] = r;
                    }
                    _ => {
                        let r = a.wrapping_sub(imm);
                        self.cpu.set_nz(r);
                        self.cpu.set_c(a >= imm);
                        self.cpu.set_v(((a ^ imm) & (a ^ r)) >> 31 != 0);
                        self.cpu.r[rd] = r;
                    }
                }
            }
            0b010 => {
                if o & 0x1000 == 0 {
                    if o & 0x0800 == 0 {
                        if o & 0x0400 == 0 {
                            self.thumb_alu(o);
                        } else {
                            self.thumb_hireg(o);
                        }
                    } else {
                        // PC-relative load
                        let rd = ((o >> 8) & 7) as usize;
                        let imm = (o & 0xFF) * 4;
                        let base = (self.cpu.r[15] & !2).wrapping_add(imm);
                        let v = self.read32(base, false);
                        self.idle(1);
                        self.cpu.r[rd] = v;
                    }
                } else {
                    // load/store register offset / sign-extended
                    let ro = ((o >> 6) & 7) as usize;
                    let rb = ((o >> 3) & 7) as usize;
                    let rd = (o & 7) as usize;
                    let addr = self.cpu.r[rb].wrapping_add(self.cpu.r[ro]);
                    if o & 0x0200 == 0 {
                        let l = o & 0x0800 != 0;
                        let b = o & 0x0400 != 0;
                        if l {
                            let v = if b {
                                self.read8(addr, false) as u32
                            } else {
                                self.read32(addr, false).rotate_right((addr & 3) * 8)
                            };
                            self.idle(1);
                            self.cpu.r[rd] = v;
                        } else {
                            let v = self.cpu.r[rd];
                            if b {
                                self.write8(addr, v as u8, false);
                            } else {
                                self.write32(addr, v, false);
                            }
                        }
                    } else {
                        let opc = (o >> 10) & 3;
                        match opc {
                            0 => {
                                let v = self.cpu.r[rd] as u16;
                                self.write16(addr, v, false);
                            }
                            1 => {
                                let v = self.read8(addr, false) as i8 as i32 as u32;
                                self.idle(1);
                                self.cpu.r[rd] = v;
                            }
                            2 => {
                                let x = self.read16(addr, false) as u32;
                                let v = if addr & 1 != 0 { x.rotate_right(8) } else { x };
                                self.idle(1);
                                self.cpu.r[rd] = v;
                            }
                            _ => {
                                let v = if addr & 1 != 0 {
                                    (self.read16(addr, false) >> 8) as i8 as i32 as u32
                                } else {
                                    self.read16(addr, false) as i16 as i32 as u32
                                };
                                self.idle(1);
                                self.cpu.r[rd] = v;
                            }
                        }
                    }
                }
            }
            0b011 => {
                // load/store immediate offset
                let b = o & 0x1000 != 0;
                let l = o & 0x0800 != 0;
                let off = (o >> 6) & 0x1F;
                let rb = ((o >> 3) & 7) as usize;
                let rd = (o & 7) as usize;
                let addr = if b {
                    self.cpu.r[rb].wrapping_add(off)
                } else {
                    self.cpu.r[rb].wrapping_add(off * 4)
                };
                if l {
                    let v = if b {
                        self.read8(addr, false) as u32
                    } else {
                        self.read32(addr, false).rotate_right((addr & 3) * 8)
                    };
                    self.idle(1);
                    self.cpu.r[rd] = v;
                } else {
                    let v = self.cpu.r[rd];
                    if b {
                        self.write8(addr, v as u8, false);
                    } else {
                        self.write32(addr, v, false);
                    }
                }
            }
            0b100 => {
                if o & 0x1000 == 0 {
                    // load/store halfword
                    let l = o & 0x0800 != 0;
                    let off = ((o >> 6) & 0x1F) * 2;
                    let rb = ((o >> 3) & 7) as usize;
                    let rd = (o & 7) as usize;
                    let addr = self.cpu.r[rb].wrapping_add(off);
                    if l {
                        let x = self.read16(addr, false) as u32;
                        let v = if addr & 1 != 0 { x.rotate_right(8) } else { x };
                        self.idle(1);
                        self.cpu.r[rd] = v;
                    } else {
                        let v = self.cpu.r[rd] as u16;
                        self.write16(addr, v, false);
                    }
                } else {
                    // SP-relative
                    let l = o & 0x0800 != 0;
                    let rd = ((o >> 8) & 7) as usize;
                    let imm = (o & 0xFF) * 4;
                    let addr = self.cpu.r[13].wrapping_add(imm);
                    if l {
                        let v = self.read32(addr, false).rotate_right((addr & 3) * 8);
                        self.idle(1);
                        self.cpu.r[rd] = v;
                    } else {
                        let v = self.cpu.r[rd];
                        self.write32(addr, v, false);
                    }
                }
            }
            0b101 => {
                if o & 0x1000 == 0 {
                    // load address
                    let sp = o & 0x0800 != 0;
                    let rd = ((o >> 8) & 7) as usize;
                    let imm = (o & 0xFF) * 4;
                    let v = if sp {
                        self.cpu.r[13].wrapping_add(imm)
                    } else {
                        (self.cpu.r[15] & !2).wrapping_add(imm)
                    };
                    self.cpu.r[rd] = v;
                } else if (o & 0x0F00) == 0x0000 {
                    // add offset to SP
                    let imm = (o & 0x7F) * 4;
                    if o & 0x80 != 0 {
                        self.cpu.r[13] = self.cpu.r[13].wrapping_sub(imm);
                    } else {
                        self.cpu.r[13] = self.cpu.r[13].wrapping_add(imm);
                    }
                } else if (o & 0x0600) == 0x0400 {
                    self.thumb_push_pop(o);
                } else {
                    // undefined (bkpt etc.)
                }
            }
            0b110 => {
                if o & 0x1000 == 0 {
                    self.thumb_ldm_stm(o);
                } else {
                    let cond = (o >> 8) & 0xF;
                    if cond == 0xF {
                        let lr = self.cpu.cur_pc.wrapping_add(2);
                        self.exception(0x08, MODE_SVC, lr);
                    } else if cond == 0xE {
                        // undefined
                    } else if self.cpu.cond(cond) {
                        let off = ((o & 0xFF) as u8 as i8 as i32) * 2;
                        let target = (self.cpu.r[15] as i32).wrapping_add(off) as u32;
                        self.cpu.branched = true;
                        self.cpu.r[15] = target & !1;
                        self.branch_cost(target & !1, true);
                    }
                }
            }
            _ => {
                if o & 0x1000 == 0 {
                    // unconditional branch
                    let off = (((o & 0x7FF) << 21) as i32 >> 20) as u32;
                    let target = self.cpu.r[15].wrapping_add(off);
                    self.cpu.branched = true;
                    self.cpu.r[15] = target & !1;
                    self.branch_cost(target & !1, true);
                } else if o & 0x0800 == 0 {
                    // BL high
                    let off = (((o & 0x7FF) << 21) as i32 >> 9) as u32;
                    self.cpu.r[14] = self.cpu.r[15].wrapping_add(off);
                } else {
                    // BL low
                    let target = self.cpu.r[14].wrapping_add(((o & 0x7FF) as u32) << 1);
                    let ret = self.cpu.cur_pc.wrapping_add(2) | 1;
                    self.cpu.r[14] = ret;
                    self.cpu.branched = true;
                    self.cpu.r[15] = target & !1;
                    self.branch_cost(target & !1, true);
                }
            }
        }
    }

    pub fn shift_val_pub(
        &mut self,
        typ: u32,
        val: u32,
        amount: u32,
        imm: bool,
        carry: &mut bool,
    ) -> u32 {
        match typ {
            0 => {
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
                if imm && amount == 0 {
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

    fn thumb_alu(&mut self, o: u32) {
        let opc = (o >> 6) & 0xF;
        let rs = ((o >> 3) & 7) as usize;
        let rd = (o & 7) as usize;
        let a = self.cpu.r[rd];
        let b = self.cpu.r[rs];
        let cin = (self.cpu.cpsr & FLAG_C != 0) as u32;
        let mut carry = self.cpu.cpsr & FLAG_C != 0;
        match opc {
            0x0 => {
                let r = a & b;
                self.cpu.set_nz(r);
                self.cpu.r[rd] = r;
            }
            0x1 => {
                let r = a ^ b;
                self.cpu.set_nz(r);
                self.cpu.r[rd] = r;
            }
            0x2 => {
                let r = self.shift_val_pub(0, a, b & 0xFF, false, &mut carry);
                self.idle(1);
                self.cpu.set_nz(r);
                self.cpu.set_c(carry);
                self.cpu.r[rd] = r;
            }
            0x3 => {
                let r = self.shift_val_pub(1, a, b & 0xFF, false, &mut carry);
                self.idle(1);
                self.cpu.set_nz(r);
                self.cpu.set_c(carry);
                self.cpu.r[rd] = r;
            }
            0x4 => {
                let r = self.shift_val_pub(2, a, b & 0xFF, false, &mut carry);
                self.idle(1);
                self.cpu.set_nz(r);
                self.cpu.set_c(carry);
                self.cpu.r[rd] = r;
            }
            0x5 => {
                let t = a as u64 + b as u64 + cin as u64;
                let r = t as u32;
                self.cpu.set_nz(r);
                self.cpu.set_c(t > 0xFFFF_FFFF);
                self.cpu.set_v((!(a ^ b) & (a ^ r)) >> 31 != 0);
                self.cpu.r[rd] = r;
            }
            0x6 => {
                let t = (a as u64).wrapping_sub(b as u64).wrapping_sub(1 - cin as u64);
                let r = t as u32;
                self.cpu.set_nz(r);
                self.cpu.set_c(a as u64 >= b as u64 + (1 - cin) as u64);
                self.cpu.set_v(((a ^ b) & (a ^ r)) >> 31 != 0);
                self.cpu.r[rd] = r;
            }
            0x7 => {
                let r = self.shift_val_pub(3, a, b & 0xFF, false, &mut carry);
                self.idle(1);
                self.cpu.set_nz(r);
                self.cpu.set_c(carry);
                self.cpu.r[rd] = r;
            }
            0x8 => {
                let r = a & b;
                self.cpu.set_nz(r);
            }
            0x9 => {
                let r = 0u32.wrapping_sub(b);
                self.cpu.set_nz(r);
                self.cpu.set_c(0 >= b);
                self.cpu.set_v((b & r) >> 31 != 0);
                self.cpu.r[rd] = r;
            }
            0xA => {
                let r = a.wrapping_sub(b);
                self.cpu.set_nz(r);
                self.cpu.set_c(a >= b);
                self.cpu.set_v(((a ^ b) & (a ^ r)) >> 31 != 0);
            }
            0xB => {
                let t = a as u64 + b as u64;
                let r = t as u32;
                self.cpu.set_nz(r);
                self.cpu.set_c(t > 0xFFFF_FFFF);
                self.cpu.set_v((!(a ^ b) & (a ^ r)) >> 31 != 0);
            }
            0xC => {
                let r = a | b;
                self.cpu.set_nz(r);
                self.cpu.r[rd] = r;
            }
            0xD => {
                let r = a.wrapping_mul(b);
                self.idle(mul_cycles(a));
                self.cpu.set_nz(r);
                self.cpu.r[rd] = r;
            }
            0xE => {
                let r = a & !b;
                self.cpu.set_nz(r);
                self.cpu.r[rd] = r;
            }
            _ => {
                let r = !b;
                self.cpu.set_nz(r);
                self.cpu.r[rd] = r;
            }
        }
    }

    fn thumb_hireg(&mut self, o: u32) {
        let opc = (o >> 8) & 3;
        let h1 = (o >> 7) & 1;
        let h2 = (o >> 6) & 1;
        let rs = (((o >> 3) & 7) | (h2 << 3)) as usize;
        let rd = ((o & 7) | (h1 << 3)) as usize;
        let a = self.cpu.r[rd];
        let b = self.cpu.r[rs];
        match opc {
            0 => {
                let r = a.wrapping_add(b);
                self.set_reg(rd, r);
            }
            1 => {
                let r = a.wrapping_sub(b);
                self.cpu.set_nz(r);
                self.cpu.set_c(a >= b);
                self.cpu.set_v(((a ^ b) & (a ^ r)) >> 31 != 0);
            }
            2 => {
                self.set_reg(rd, b);
            }
            _ => {
                // BX
                if b & 1 != 0 {
                    self.cpu.cpsr |= FLAG_T;
                    self.cpu.branched = true;
                    self.cpu.r[15] = b & !1;
                    self.branch_cost(b & !1, true);
                } else {
                    self.cpu.cpsr &= !FLAG_T;
                    self.cpu.branched = true;
                    self.cpu.r[15] = b & !3;
                    self.branch_cost(b & !3, false);
                }
            }
        }
    }

    fn thumb_push_pop(&mut self, o: u32) {
        let l = o & 0x0800 != 0;
        let r = o & 0x0100 != 0;
        let list = o & 0xFF;
        let mut count = list.count_ones();
        if r {
            count += 1;
        }
        if count == 0 {
            // empty list edge case
            if l {
                let addr = self.cpu.r[13];
                let v = self.read32(addr, false);
                self.set_reg(15, v);
                self.cpu.r[13] = addr.wrapping_add(0x40);
            } else {
                let addr = self.cpu.r[13].wrapping_sub(0x40);
                let v = self.cpu.r[15].wrapping_add(2);
                self.write32(addr, v, false);
                self.cpu.r[13] = addr;
            }
            return;
        }
        if l {
            let mut addr = self.cpu.r[13];
            let mut seq = false;
            for i in 0..8usize {
                if list & (1 << i) != 0 {
                    let v = self.read32(addr, seq);
                    seq = true;
                    self.cpu.r[i] = v;
                    addr = addr.wrapping_add(4);
                }
            }
            if r {
                let v = self.read32(addr, seq);
                addr = addr.wrapping_add(4);
                self.cpu.r[13] = addr;
                self.idle(1);
                self.set_reg(15, v);
                return;
            }
            self.cpu.r[13] = addr;
            self.idle(1);
        } else {
            let mut addr = self.cpu.r[13].wrapping_sub(count * 4);
            self.cpu.r[13] = addr;
            let mut seq = false;
            for i in 0..8usize {
                if list & (1 << i) != 0 {
                    let v = self.cpu.r[i];
                    self.write32(addr, v, seq);
                    seq = true;
                    addr = addr.wrapping_add(4);
                }
            }
            if r {
                let v = self.cpu.r[14];
                self.write32(addr, v, seq);
            }
        }
    }

    fn thumb_ldm_stm(&mut self, o: u32) {
        let l = o & 0x0800 != 0;
        let rb = ((o >> 8) & 7) as usize;
        let list = o & 0xFF;
        let base = self.cpu.r[rb];
        if list == 0 {
            if l {
                let v = self.read32(base, false);
                self.set_reg(15, v);
            } else {
                let v = self.cpu.r[15].wrapping_add(2);
                self.write32(base, v, false);
            }
            self.cpu.r[rb] = base.wrapping_add(0x40);
            return;
        }
        let count = list.count_ones();
        let final_base = base.wrapping_add(count * 4);
        let mut addr = base;
        let mut seq = false;
        if l {
            self.cpu.r[rb] = final_base;
            for i in 0..8usize {
                if list & (1 << i) != 0 {
                    let v = self.read32(addr, seq);
                    seq = true;
                    self.cpu.r[i] = v;
                    addr = addr.wrapping_add(4);
                }
            }
            self.idle(1);
        } else {
            let first = list.trailing_zeros() as usize;
            for i in 0..8usize {
                if list & (1 << i) != 0 {
                    let v = if i == rb && i != first {
                        final_base
                    } else {
                        self.cpu.r[i]
                    };
                    self.write32(addr, v, seq);
                    seq = true;
                    addr = addr.wrapping_add(4);
                }
            }
            self.cpu.r[rb] = final_base;
        }
    }
}
