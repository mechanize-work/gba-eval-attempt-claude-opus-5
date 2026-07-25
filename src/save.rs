// Cartridge backup memory: SRAM, Flash, EEPROM.

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum SaveKind {
    None,
    Sram,
    Flash64,
    Flash128,
    Eeprom512,
    Eeprom8k,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum FlashState {
    Ready,
    Cmd1,
    Cmd2,
    WriteByte,
    BankSelect,
}

pub struct Save {
    pub kind: SaveKind,
    pub data: Vec<u8>,
    // flash
    fstate: FlashState,
    erase_mode: bool,
    id_mode: bool,
    bank: usize,
    // eeprom
    ee_bits: Vec<u8>,
    ee_addr_bits: usize,
    ee_read_buf: Vec<u8>,
    ee_read_pos: usize,
    ee_reading: bool,
}

impl Save {
    pub fn new() -> Self {
        Save {
            kind: SaveKind::None,
            data: vec![0xFFu8; 128 * 1024],
            fstate: FlashState::Ready,
            erase_mode: false,
            id_mode: false,
            bank: 0,
            ee_bits: Vec::with_capacity(128),
            ee_addr_bits: 6,
            ee_read_buf: Vec::with_capacity(80),
            ee_read_pos: 0,
            ee_reading: false,
        }
    }

    pub fn reset(&mut self) {
        self.fstate = FlashState::Ready;
        self.erase_mode = false;
        self.id_mode = false;
        self.bank = 0;
        self.ee_bits.clear();
        self.ee_read_buf.clear();
        self.ee_read_pos = 0;
        self.ee_reading = false;
        for b in self.data.iter_mut() {
            *b = 0xFF;
        }
    }

    pub fn detect(&mut self, rom: &[u8]) {
        let pats: [(&[u8], SaveKind); 6] = [
            (b"EEPROM_V", SaveKind::Eeprom8k),
            (b"SRAM_V", SaveKind::Sram),
            (b"SRAM_F_V", SaveKind::Sram),
            (b"FLASH_V", SaveKind::Flash64),
            (b"FLASH512_V", SaveKind::Flash64),
            (b"FLASH1M_V", SaveKind::Flash128),
        ];
        let mut found = SaveKind::None;
        let n = rom.len();
        let mut i = 0;
        while i + 12 <= n {
            for (p, k) in pats.iter() {
                if rom[i..].starts_with(p) {
                    // prefer more specific
                    if *k == SaveKind::Flash128 {
                        found = SaveKind::Flash128;
                    } else if found == SaveKind::None {
                        found = *k;
                    }
                }
            }
            i += 4;
        }
        self.kind = found;
        self.reset();
    }

    pub fn is_eeprom(&self) -> bool {
        matches!(self.kind, SaveKind::Eeprom512 | SaveKind::Eeprom8k)
    }

    fn flash_size(&self) -> usize {
        match self.kind {
            SaveKind::Flash128 => 128 * 1024,
            _ => 64 * 1024,
        }
    }

    pub fn read(&mut self, addr: u32) -> u8 {
        match self.kind {
            SaveKind::Sram => {
                let off = (addr as usize) & 0x7FFF;
                self.data[off]
            }
            SaveKind::Flash64 | SaveKind::Flash128 => {
                let off = (addr as usize) & 0xFFFF;
                if self.id_mode {
                    let (man, dev) = if self.kind == SaveKind::Flash128 {
                        (0x62u8, 0x13u8)
                    } else {
                        (0x32u8, 0x1Bu8)
                    };
                    return match off {
                        0 => man,
                        1 => dev,
                        _ => 0xFF,
                    };
                }
                self.data[self.bank * 0x10000 + off]
            }
            _ => 0xFF,
        }
    }

    pub fn write(&mut self, addr: u32, v: u8) {
        match self.kind {
            SaveKind::Sram => {
                let off = (addr as usize) & 0x7FFF;
                self.data[off] = v;
            }
            SaveKind::Flash64 | SaveKind::Flash128 => self.flash_write(addr, v),
            _ => {}
        }
    }

    fn flash_write(&mut self, addr: u32, v: u8) {
        let off = (addr as usize) & 0xFFFF;
        match self.fstate {
            FlashState::WriteByte => {
                let idx = self.bank * 0x10000 + off;
                if idx < self.data.len() {
                    self.data[idx] &= v;
                }
                self.fstate = FlashState::Ready;
                return;
            }
            FlashState::BankSelect => {
                if self.kind == SaveKind::Flash128 {
                    self.bank = (v & 1) as usize;
                }
                self.fstate = FlashState::Ready;
                return;
            }
            _ => {}
        }
        match self.fstate {
            FlashState::Ready => {
                if off == 0x5555 && v == 0xAA {
                    self.fstate = FlashState::Cmd1;
                }
            }
            FlashState::Cmd1 => {
                if off == 0x2AAA && v == 0x55 {
                    self.fstate = FlashState::Cmd2;
                } else {
                    self.fstate = FlashState::Ready;
                }
            }
            FlashState::Cmd2 => {
                self.fstate = FlashState::Ready;
                if off == 0x5555 {
                    match v {
                        0x90 => self.id_mode = true,
                        0xF0 => self.id_mode = false,
                        0x80 => self.erase_mode = true,
                        0x10 => {
                            if self.erase_mode {
                                let sz = self.flash_size();
                                for b in self.data[..sz].iter_mut() {
                                    *b = 0xFF;
                                }
                                self.erase_mode = false;
                            }
                        }
                        0xA0 => self.fstate = FlashState::WriteByte,
                        0xB0 => {
                            if self.kind == SaveKind::Flash128 {
                                self.fstate = FlashState::BankSelect;
                            }
                        }
                        _ => {}
                    }
                } else if v == 0x30 && self.erase_mode {
                    let sector = off & 0xF000;
                    let base = self.bank * 0x10000 + sector;
                    for i in 0..0x1000 {
                        if base + i < self.data.len() {
                            self.data[base + i] = 0xFF;
                        }
                    }
                    self.erase_mode = false;
                }
            }
            _ => {}
        }
    }

    // ---------------- EEPROM ----------------

    pub fn eeprom_set_dma_len(&mut self, len: u32, reading: bool) {
        if reading {
            return;
        }
        match len {
            9 | 73 => {
                self.ee_addr_bits = 6;
                self.kind = SaveKind::Eeprom512;
            }
            17 | 81 => {
                self.ee_addr_bits = 14;
                self.kind = SaveKind::Eeprom8k;
            }
            _ => {}
        }
        self.ee_bits.clear();
    }

    pub fn eeprom_write_bit(&mut self, b: u8) {
        if self.ee_reading {
            return;
        }
        self.ee_bits.push(b & 1);
        let n = self.ee_bits.len();
        if n < 2 {
            return;
        }
        let cmd = (self.ee_bits[0] << 1) | self.ee_bits[1];
        let ab = self.ee_addr_bits;
        if cmd == 0b11 {
            // read request: 2 + ab + 1
            if n == 2 + ab + 1 {
                let mut addr = 0usize;
                for i in 0..ab {
                    addr = (addr << 1) | self.ee_bits[2 + i] as usize;
                }
                let byte_addr = (addr * 8) & (self.eeprom_size() - 1);
                self.ee_read_buf.clear();
                for _ in 0..4 {
                    self.ee_read_buf.push(0);
                }
                for i in 0..8 {
                    let by = self.data[byte_addr + i];
                    for bit in (0..8).rev() {
                        self.ee_read_buf.push((by >> bit) & 1);
                    }
                }
                self.ee_read_pos = 0;
                self.ee_reading = true;
                self.ee_bits.clear();
            }
        } else if cmd == 0b10 {
            // write request: 2 + ab + 64 + 1
            if n == 2 + ab + 64 + 1 {
                let mut addr = 0usize;
                for i in 0..ab {
                    addr = (addr << 1) | self.ee_bits[2 + i] as usize;
                }
                let byte_addr = (addr * 8) & (self.eeprom_size() - 1);
                for i in 0..8 {
                    let mut by = 0u8;
                    for bit in 0..8 {
                        by = (by << 1) | self.ee_bits[2 + ab + i * 8 + bit];
                    }
                    self.data[byte_addr + i] = by;
                }
                self.ee_bits.clear();
            }
        } else {
            self.ee_bits.clear();
        }
        if self.ee_bits.len() > 200 {
            self.ee_bits.clear();
        }
    }

    pub fn eeprom_read_bit(&mut self) -> u8 {
        if !self.ee_reading {
            return 1;
        }
        let b = self.ee_read_buf[self.ee_read_pos];
        self.ee_read_pos += 1;
        if self.ee_read_pos >= self.ee_read_buf.len() {
            self.ee_reading = false;
            self.ee_read_pos = 0;
        }
        b
    }

    fn eeprom_size(&self) -> usize {
        if self.kind == SaveKind::Eeprom512 {
            512
        } else {
            8192
        }
    }
}
