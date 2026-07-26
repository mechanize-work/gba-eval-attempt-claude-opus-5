// GBA PPU: modes 0-5, sprites, windows, mosaic, blending.

pub const WIDTH: usize = 240;
pub const HEIGHT: usize = 160;


#[inline(always)]
pub fn rgb555_to_rgba(c: u16) -> u32 {
    let r = (c & 0x1F) as u32;
    let g = ((c >> 5) & 0x1F) as u32;
    let b = ((c >> 10) & 0x1F) as u32;
    let r8 = (r << 3) | (r >> 2);
    let g8 = (g << 3) | (g >> 2);
    let b8 = (b << 3) | (b >> 2);
    0xFF00_0000 | (b8 << 16) | (g8 << 8) | r8
}

// Layer ids for blending
const OBJ_BUDGET_FULL: i32 = 1232;
const OBJ_BUDGET_HB: i32 = 960;
const LAYER_BG0: u8 = 0;
const LAYER_OBJ: u8 = 4;
const LAYER_BD: u8 = 5;

/// Cycles an object needs before it writes its first pixel; when the per-line
/// budget runs out mid-object this is what is left undrawn.
const NORMAL_SETUP: i32 = 6;

/// The source position an object's horizontal mosaic is holding.
#[derive(Clone, Copy, PartialEq)]
enum Hold {
    /// nothing held yet: this pixel fetches for itself
    Empty,
    /// the block started on a transparent texel, so the block is transparent
    Transparent,
    Pos((i32, i32)),
}

/// What happened when an object tried to put a pixel on the line.
#[derive(Clone, Copy, PartialEq)]
enum ObjFetch {
    /// another object owns the pixel, so nothing was read
    Blocked,
    /// read, but the texel is transparent
    Transparent,
    Drew,
}

/// Tile number an object pixel reads. With 2D mapping the character data is a
/// 32-tile-wide grid and a sprite wraps back to the left edge of that grid,
/// while a 1D sprite is just a run of tiles. `step` is 1 for 16-colour tiles
/// and 2 for 256-colour ones.
fn obj_tile(base: usize, tile_x: usize, tile_y: usize, w: usize, one_d: bool, step: usize) -> usize {
    if one_d {
        base + (tile_y * (w / 8) + tile_x) * step
    } else {
        let col = (base % 32 + tile_x * step) % 32;
        (base / 32 + tile_y) * 32 + col
    }
}
const AFFINE_SETUP: i32 = 16;

#[derive(Clone, Copy, Default)]
pub struct ObjPixel {
    pub color: u16, // 15-bit color, bit15 = opaque
    pub prio: u8,
    pub semi: bool,
}

pub struct Ppu {
    pub vram: Box<[u8]>,
    pub pram: Box<[u8]>,
    pub oam: Box<[u8]>,

    pub dispcnt: u16,
    pub green_swap: u16,
    pub dispstat: u16,
    pub vcount: u16,
    pub bgcnt: [u16; 4],
    pub bghofs: [u16; 4],
    pub bgvofs: [u16; 4],
    pub bgpa: [i16; 2],
    pub bgpb: [i16; 2],
    pub bgpc: [i16; 2],
    pub bgpd: [i16; 2],
    pub bgx_ref: [i32; 2],
    pub bgy_ref: [i32; 2],
    pub bgx: [i32; 2],
    pub bgy: [i32; 2],
    pub win_h: [u16; 2],
    pub win_v: [u16; 2],
    pub winin: u16,
    pub winout: u16,
    pub mosaic: u16,
    pub bldcnt: u16,
    pub bldalpha: u16,
    pub bldy: u16,

    pub framebuffer: Box<[u32]>,
    /// snapshot handed to the host at end of frame
    pub present: Box<[u32]>,

    // scratch line buffers
    bg_line: [[u16; WIDTH]; 4],
    obj: [ObjPixel; WIDTH],
    obj_win: [bool; WIDTH],
    win_mask: [u8; WIDTH],
    // mosaic bg vertical counters
    pub mos_bg_y: [u32; 4],
    /// window vertical range latches: set at Y1, cleared at Y2, and they keep
    /// their state across frames when Y2 is never reached
    pub win_v_active: [bool; 2],
    pub dbg: bool,
    pub dbg_on: bool,
    pub dbg_row: usize,
    pub line_blank: bool,
    pub dbg_budget: i32,
    pub dbg_x: usize,
}

impl Ppu {
    pub fn new() -> Self {
        Ppu {
            vram: vec![0u8; 96 * 1024].into_boxed_slice(),
            pram: vec![0u8; 1024].into_boxed_slice(),
            oam: vec![0u8; 1024].into_boxed_slice(),
            dispcnt: 0,
            green_swap: 0,
            dispstat: 0,
            vcount: 0,
            bgcnt: [0; 4],
            bghofs: [0; 4],
            bgvofs: [0; 4],
            bgpa: [0x100; 2],
            bgpb: [0; 2],
            bgpc: [0; 2],
            bgpd: [0x100; 2],
            bgx_ref: [0; 2],
            bgy_ref: [0; 2],
            bgx: [0; 2],
            bgy: [0; 2],
            win_h: [0; 2],
            win_v: [0; 2],
            winin: 0,
            winout: 0,
            mosaic: 0,
            bldcnt: 0,
            bldalpha: 0,
            bldy: 0,
            framebuffer: vec![0xFF00_0000u32; WIDTH * HEIGHT].into_boxed_slice(),
            present: vec![0xFF00_0000u32; WIDTH * HEIGHT].into_boxed_slice(),
            bg_line: [[0; WIDTH]; 4],
            obj: [ObjPixel::default(); WIDTH],
            obj_win: [false; WIDTH],
            win_mask: [0x3F; WIDTH],
            mos_bg_y: [0; 4],
            win_v_active: [false; 2],
            dbg: false,
            dbg_on: false,
            dbg_row: 0,
            line_blank: false,
            dbg_budget: -1,
            dbg_x: 144,
        }
    }

    pub fn reset(&mut self) {
        for b in self.vram.iter_mut() {
            *b = 0;
        }
        for b in self.pram.iter_mut() {
            *b = 0;
        }
        for b in self.oam.iter_mut() {
            *b = 0;
        }
        self.dispcnt = 0x0080;
        self.green_swap = 0;
        self.dispstat = 0;
        self.vcount = 0;
        self.bgcnt = [0; 4];
        self.bghofs = [0; 4];
        self.bgvofs = [0; 4];
        self.bgpa = [0x100; 2];
        self.bgpb = [0; 2];
        self.bgpc = [0; 2];
        self.bgpd = [0x100; 2];
        self.bgx_ref = [0; 2];
        self.bgy_ref = [0; 2];
        self.bgx = [0; 2];
        self.bgy = [0; 2];
        self.win_h = [0; 2];
        self.win_v = [0; 2];
        self.winin = 0;
        self.winout = 0;
        self.mosaic = 0;
        self.bldcnt = 0;
        self.bldalpha = 0;
        self.bldy = 0;
        self.mos_bg_y = [0; 4];
        self.win_v_active = [false; 2];
        for p in self.framebuffer.iter_mut() {
            *p = 0xFF00_0000;
        }
        for p in self.present.iter_mut() {
            *p = 0xFF00_0000;
        }
    }

    /// Character data fetches wrap inside the first 64 KiB of VRAM.
    #[inline(always)]
    fn vwrap(off: usize) -> usize {
        off & 0xFFFF
    }

    /// Screen-map fetches can reach past the 64 KiB background area.
    #[inline(always)]
    fn vwrap_map(off: usize) -> usize {
        let a = off & 0x1FFFF;
        if a >= 0x18000 {
            a - 0x8000
        } else {
            a
        }
    }

    #[inline(always)]
    fn vram8m(&self, off: usize) -> u8 {
        self.vram[Self::vwrap_map(off)]
    }

    #[inline(always)]
    fn vram16m(&self, off: usize) -> u16 {
        let a = Self::vwrap_map(off & !1);
        u16::from_le_bytes([self.vram[a], self.vram[a + 1]])
    }

    #[inline(always)]
    fn vram8w(&self, off: usize) -> u8 {
        self.vram[Self::vwrap(off)]
    }

    #[inline(always)]
    fn vram16w(&self, off: usize) -> u16 {
        let a = Self::vwrap(off & !1);
        u16::from_le_bytes([self.vram[a], self.vram[a + 1]])
    }

    #[inline(always)]
    pub fn vram16(&self, off: usize) -> u16 {
        u16::from_le_bytes([self.vram[off], self.vram[off + 1]])
    }
    #[inline(always)]
    pub fn pram16(&self, off: usize) -> u16 {
        u16::from_le_bytes([self.pram[off & 0x3FF], self.pram[(off & 0x3FF) + 1]])
    }
    #[inline(always)]
    pub fn oam16(&self, off: usize) -> u16 {
        u16::from_le_bytes([self.oam[off & 0x3FF], self.oam[(off & 0x3FF) + 1]])
    }

    /// Called when BGxX / BGxY written: reload internal reference point
    pub fn reload_ref(&mut self, i: usize) {
        self.bgx[i] = self.bgx_ref[i];
        self.bgy[i] = self.bgy_ref[i];
    }

    /// Number of scanlines to step the affine reference point back so that a
    /// mosaic'd layer reuses the first line of each mosaic block.
    #[inline]
    fn mosaic_back(&self, enabled: bool) -> i32 {
        if !enabled {
            return 0;
        }
        let mv = ((self.mosaic >> 4) & 0xF) as i32 + 1;
        if mv <= 1 {
            0
        } else {
            (self.vcount as i32) % mv
        }
    }

    /// Evaluate the window vertical comparators for the scanline about to be
    /// drawn.
    pub fn update_window_v(&mut self, vcount: u16) {
        for w in 0..2 {
            let v = self.win_v[w];
            let y1 = (v >> 8) & 0xFF;
            let y2 = v & 0xFF;
            if vcount == y2 {
                self.win_v_active[w] = false;
            }
            if vcount == y1 {
                self.win_v_active[w] = true;
            }
        }
    }

    pub fn advance_affine(&mut self) {
        for i in 0..2 {
            self.bgx[i] = self.bgx[i].wrapping_add(self.bgpb[i] as i32);
            self.bgy[i] = self.bgy[i].wrapping_add(self.bgpd[i] as i32);
        }
    }

    // ---------------- rendering ----------------

    pub fn render_line(&mut self, line: u16) {
        self.render_span(line, 0, WIDTH);
    }

    /// Render pixels [x0, x1) of `line`. Splitting a line lets a register write
    /// that lands mid-scanline affect only the pixels after it.
    pub fn render_span(&mut self, line: u16, x0: usize, x1: usize) {
        // Forced blank whites out the whole scanline, even if it was only set
        // (or only cleared) part-way through it, so sample it on every span --
        // including the empty one a write at the very start of a line makes.
        if self.dispcnt & 0x0080 != 0 && (line as usize) < HEIGHT {
            self.line_blank = true;
        }
        if x0 >= x1 {
            return;
        }
        let y = line as usize;
        let dbg_save = self.dbg;
        self.dbg = self.dbg_on && y == self.dbg_row;
        if y >= HEIGHT {
            return;
        }
        if self.line_blank {
            let base = y * WIDTH;
            for x in 0..x1 {
                self.framebuffer[base + x] = 0xFFFF_FFFF;
            }
            return;
        }

        let mode = (self.dispcnt & 7) as u32;

        // Objects are evaluated once per line, at the first span of that line.
        if x0 == 0 {
            for i in 0..WIDTH {
                self.obj[i] = ObjPixel::default();
                self.obj_win[i] = false;
            }
        }

        let bg_enabled = [
            self.dispcnt & 0x0100 != 0,
            self.dispcnt & 0x0200 != 0,
            self.dispcnt & 0x0400 != 0,
            self.dispcnt & 0x0800 != 0,
        ];
        let obj_enabled = self.dispcnt & 0x1000 != 0;

        let mut active: [bool; 4] = [false; 4];
        match mode {
            0 => {
                for b in 0..4 {
                    if bg_enabled[b] {
                        self.render_text_bg(b, y, x0, x1);
                        active[b] = true;
                    }
                }
            }
            1 => {
                for b in 0..2 {
                    if bg_enabled[b] {
                        self.render_text_bg(b, y, x0, x1);
                        active[b] = true;
                    }
                }
                if bg_enabled[2] {
                    self.render_affine_bg(2, x0, x1);
                    active[2] = true;
                }
            }
            2 => {
                for b in 2..4 {
                    if bg_enabled[b] {
                        self.render_affine_bg(b, x0, x1);
                        active[b] = true;
                    }
                }
            }
            3 => {
                if bg_enabled[2] {
                    self.render_bitmap_mode3(x0, x1);
                    active[2] = true;
                }
            }
            4 => {
                if bg_enabled[2] {
                    self.render_bitmap_mode4(x0, x1);
                    active[2] = true;
                }
            }
            5 => {
                if bg_enabled[2] {
                    self.render_bitmap_mode5(x0, x1);
                    active[2] = true;
                }
            }
            _ => {}
        }

        if obj_enabled && x0 == 0 {
            self.render_objects(y);
        }

        self.compute_window_mask(y, x0, x1);
        self.compose(y, &active, x0, x1);
        self.dbg = dbg_save;
    }

    fn compute_window_mask(&mut self, _y: usize, sx0: usize, sx1: usize) {
        let w0 = self.dispcnt & 0x2000 != 0;
        let w1 = self.dispcnt & 0x4000 != 0;
        let wo = self.dispcnt & 0x8000 != 0;
        if !w0 && !w1 && !wo {
            for x in sx0..sx1 {
                self.win_mask[x] = 0x3F;
            }
            return;
        }
        let outside = (self.winout & 0x3F) as u8;
        let objwin = ((self.winout >> 8) & 0x3F) as u8;
        for x in sx0..sx1 {
            self.win_mask[x] = outside;
        }
        // The object window applies whenever windowing is on at all, whether or
        // not its own enable bit is set.
        let _ = wo;
        {
            for x in sx0..sx1 {
                if self.obj_win[x] {
                    self.win_mask[x] = objwin;
                }
            }
        }
        // win1 then win0 (win0 higher priority)
        for w in (0..2).rev() {
            let en = if w == 0 { w0 } else { w1 };
            if !en {
                continue;
            }
            if !self.win_v_active[w] {
                continue;
            }
            let h = self.win_h[w];
            let x1 = (h >> 8) as usize;
            let x2 = ((h & 0xFF) as usize).min(WIDTH);
            let bits = if w == 0 {
                (self.winin & 0x3F) as u8
            } else {
                ((self.winin >> 8) & 0x3F) as u8
            };
            if x1 > x2 {
                for x in x1.min(WIDTH)..WIDTH {
                    self.win_mask[x] = bits;
                }
                for x in 0..x2 {
                    self.win_mask[x] = bits;
                }
            } else {
                for x in x1..x2 {
                    self.win_mask[x] = bits;
                }
            }
        }
    }

    #[inline]
    fn text_entry(
        &self,
        screen_base: usize,
        w_tiles: usize,
        h_tiles: usize,
        map_x: usize,
        map_y: usize,
    ) -> u16 {
        let mut sb = screen_base;
        if w_tiles == 64 && map_x >= 32 {
            sb += 0x800;
        }
        if h_tiles == 64 && map_y >= 32 {
            sb += if w_tiles == 64 { 0x1000 } else { 0x800 };
        }
        self.vram16m(sb + ((map_y % 32) * 32 + (map_x % 32)) * 2)
    }

    fn render_text_bg(&mut self, bg: usize, y: usize, x0: usize, x1: usize) {
        let cnt = self.bgcnt[bg];
        let char_base = (((cnt >> 2) & 3) as usize) * 0x4000;
        let screen_base = (((cnt >> 8) & 0x1F) as usize) * 0x800;
        let color256 = cnt & 0x80 != 0;
        let size = (cnt >> 14) & 3;
        let mosaic_en = cnt & 0x40 != 0;

        let (w_tiles, h_tiles) = match size {
            0 => (32usize, 32usize),
            1 => (64, 32),
            2 => (32, 64),
            _ => (64, 64),
        };

        let mos_y = if mosaic_en {
            ((self.mosaic >> 4) & 0xF) as u32 + 1
        } else {
            1
        };
        let mos_x = if mosaic_en {
            (self.mosaic & 0xF) as u32 + 1
        } else {
            1
        };
        let hofs = self.bghofs[bg] as u32;
        let vofs = self.bgvofs[bg] as u32;
        let syy = (y as u32 - (y as u32 % mos_y)) + vofs;
        let map_y = ((syy / 8) as usize) % h_tiles;
        let tile_y = (syy % 8) as usize;

        for x in x0..x1 {
            let sxx = (x as u32 - (x as u32 % mos_x)) + hofs;
            let map_x = ((sxx / 8) as usize) % w_tiles;
            let entry = self.text_entry(screen_base, w_tiles, h_tiles, map_x, map_y);
            let tile = (entry & 0x3FF) as usize;
            let hflip = entry & 0x400 != 0;
            let vflip = entry & 0x800 != 0;
            let mut pal = ((entry >> 12) & 0xF) as usize;
            if mos_x > 1 && !color256 {
                // Horizontal mosaic latches the raw pixel value, but the palette
                // bank still comes from the map entry the fetcher has reached.
                let ux = (x as u32 + hofs) / 8;
                let e = self.text_entry(screen_base, w_tiles, h_tiles, (ux as usize) % w_tiles, map_y);
                pal = ((e >> 12) & 0xF) as usize;
            }

            let ty = if vflip { 7 - tile_y } else { tile_y };
            let tx0 = (sxx % 8) as usize;
            let tx = if hflip { 7 - tx0 } else { tx0 };

            let color;
            if color256 {
                let off = char_base + tile * 64 + ty * 8 + tx;
                let idx = self.vram8w(off) as usize;
                color = if idx == 0 {
                    0
                } else {
                    self.pram16(idx * 2) | 0x8000
                };
            } else {
                let off = char_base + tile * 32 + ty * 4 + tx / 2;
                let b = self.vram8w(off);
                let idx = if tx & 1 == 0 { b & 0xF } else { b >> 4 } as usize;
                color = if idx == 0 {
                    0
                } else {
                    self.pram16((pal * 16 + idx) * 2) | 0x8000
                };
            }
            self.bg_line[bg][x] = color;
        }
    }

    fn render_affine_bg(&mut self, bg: usize, x0: usize, x1: usize) {
        let i = bg - 2;
        let cnt = self.bgcnt[bg];
        let char_base = (((cnt >> 2) & 3) as usize) * 0x4000;
        let screen_base = (((cnt >> 8) & 0x1F) as usize) * 0x800;
        let wrap = cnt & 0x2000 != 0;
        let size = (cnt >> 14) & 3;
        let mosaic_en = cnt & 0x40 != 0;
        let n_tiles = 16usize << size; // 16,32,64,128
        let px_size = (n_tiles * 8) as i32;

        let pa = self.bgpa[i] as i32;
        let pc = self.bgpc[i] as i32;
        let mut cx = self.bgx[i];
        let mut cy = self.bgy[i];

        let back = self.mosaic_back(mosaic_en);
        cx -= (self.bgpb[i] as i32) * back;
        cy -= (self.bgpd[i] as i32) * back;
        let mos_x = if mosaic_en {
            (self.mosaic & 0xF) as u32 + 1
        } else {
            1
        };

        cx = cx.wrapping_add(pa.wrapping_mul(x0 as i32));
        cy = cy.wrapping_add(pc.wrapping_mul(x0 as i32));
        let mut last: u16 = if x0 > 0 { self.bg_line[bg][x0 - 1] } else { 0 };
        for x in x0..x1 {
            if mos_x > 1 && (x as u32) % mos_x != 0 {
                self.bg_line[bg][x] = last;
                cx = cx.wrapping_add(pa);
                cy = cy.wrapping_add(pc);
                continue;
            }
            let mut tx = cx >> 8;
            let mut ty = cy >> 8;
            cx = cx.wrapping_add(pa);
            cy = cy.wrapping_add(pc);
            let mut color = 0u16;
            let inside;
            if wrap {
                tx = tx.rem_euclid(px_size);
                ty = ty.rem_euclid(px_size);
                inside = true;
            } else {
                inside = tx >= 0 && tx < px_size && ty >= 0 && ty < px_size;
            }
            if inside {
                let map_off = screen_base + (ty as usize / 8) * n_tiles + (tx as usize / 8);
                let tile = self.vram8m(map_off) as usize;
                let off = char_base + tile * 64 + (ty as usize % 8) * 8 + (tx as usize % 8);
                let idx = self.vram8w(off) as usize;
                if idx != 0 {
                    color = self.pram16(idx * 2) | 0x8000;
                }
            }
            last = color;
            self.bg_line[bg][x] = color;
        }
    }

    fn render_bitmap_mode3(&mut self, x0: usize, x1: usize) {
        let y = self.vcount as usize;
        let mosaic_en = self.bgcnt[2] & 0x40 != 0;
        let mos_x = if mosaic_en {
            (self.mosaic & 0xF) as u32 + 1
        } else {
            1
        };
        let pa = self.bgpa[0] as i32;
        let pc = self.bgpc[0] as i32;
        let back = self.mosaic_back(mosaic_en);
        let mut cx = self.bgx[0] - (self.bgpb[0] as i32) * back;
        let mut cy = self.bgy[0] - (self.bgpd[0] as i32) * back;
        let _ = y;
        cx = cx.wrapping_add((self.bgpa[0] as i32).wrapping_mul(x0 as i32));
        cy = cy.wrapping_add((self.bgpc[0] as i32).wrapping_mul(x0 as i32));
        let mut last = if x0 > 0 { self.bg_line[2][x0 - 1] } else { 0u16 };
        for x in x0..x1 {
            if mos_x > 1 && (x as u32) % mos_x != 0 {
                self.bg_line[2][x] = last;
                cx = cx.wrapping_add(pa);
                cy = cy.wrapping_add(pc);
                continue;
            }
            let tx = cx >> 8;
            let ty = cy >> 8;
            cx = cx.wrapping_add(pa);
            cy = cy.wrapping_add(pc);
            let mut color = 0u16;
            if tx >= 0 && tx < 240 && ty >= 0 && ty < 160 {
                let off = ((ty as usize) * 240 + tx as usize) * 2;
                color = self.vram16(off) | 0x8000;
            }
            last = color;
            self.bg_line[2][x] = color;
        }
    }

    fn render_bitmap_mode4(&mut self, x0: usize, x1: usize) {
        let frame = if self.dispcnt & 0x10 != 0 { 0xA000 } else { 0 };
        let mosaic_en = self.bgcnt[2] & 0x40 != 0;
        let mos_x = if mosaic_en {
            (self.mosaic & 0xF) as u32 + 1
        } else {
            1
        };
        let pa = self.bgpa[0] as i32;
        let pc = self.bgpc[0] as i32;
        let back = self.mosaic_back(mosaic_en);
        let mut cx = self.bgx[0] - (self.bgpb[0] as i32) * back;
        let mut cy = self.bgy[0] - (self.bgpd[0] as i32) * back;
        cx = cx.wrapping_add((self.bgpa[0] as i32).wrapping_mul(x0 as i32));
        cy = cy.wrapping_add((self.bgpc[0] as i32).wrapping_mul(x0 as i32));
        let mut last = if x0 > 0 { self.bg_line[2][x0 - 1] } else { 0u16 };
        for x in x0..x1 {
            if mos_x > 1 && (x as u32) % mos_x != 0 {
                self.bg_line[2][x] = last;
                cx = cx.wrapping_add(pa);
                cy = cy.wrapping_add(pc);
                continue;
            }
            let tx = cx >> 8;
            let ty = cy >> 8;
            cx = cx.wrapping_add(pa);
            cy = cy.wrapping_add(pc);
            let mut color = 0u16;
            if tx >= 0 && tx < 240 && ty >= 0 && ty < 160 {
                let idx = self.vram[frame + (ty as usize) * 240 + tx as usize] as usize;
                if idx != 0 {
                    color = self.pram16(idx * 2) | 0x8000;
                }
            }
            last = color;
            self.bg_line[2][x] = color;
        }
    }

    fn render_bitmap_mode5(&mut self, x0: usize, x1: usize) {
        let frame = if self.dispcnt & 0x10 != 0 { 0xA000 } else { 0 };
        let mosaic_en = self.bgcnt[2] & 0x40 != 0;
        let mos_x = if mosaic_en {
            (self.mosaic & 0xF) as u32 + 1
        } else {
            1
        };
        let pa = self.bgpa[0] as i32;
        let pc = self.bgpc[0] as i32;
        let back = self.mosaic_back(mosaic_en);
        let mut cx = self.bgx[0] - (self.bgpb[0] as i32) * back;
        let mut cy = self.bgy[0] - (self.bgpd[0] as i32) * back;
        cx = cx.wrapping_add((self.bgpa[0] as i32).wrapping_mul(x0 as i32));
        cy = cy.wrapping_add((self.bgpc[0] as i32).wrapping_mul(x0 as i32));
        let mut last = if x0 > 0 { self.bg_line[2][x0 - 1] } else { 0u16 };
        for x in x0..x1 {
            if mos_x > 1 && (x as u32) % mos_x != 0 {
                self.bg_line[2][x] = last;
                cx = cx.wrapping_add(pa);
                cy = cy.wrapping_add(pc);
                continue;
            }
            let tx = cx >> 8;
            let ty = cy >> 8;
            cx = cx.wrapping_add(pa);
            cy = cy.wrapping_add(pc);
            let mut color = 0u16;
            if tx >= 0 && tx < 160 && ty >= 0 && ty < 128 {
                let off = frame + ((ty as usize) * 160 + tx as usize) * 2;
                color = self.vram16(off) | 0x8000;
            }
            last = color;
            self.bg_line[2][x] = color;
        }
    }

    fn render_objects(&mut self, y: usize) {
        // Objects are walked in OAM order for the cycle budget, but drawn back
        // to front: the reference renders from the last entry to the first, so
        // a lower-numbered object overwrites a higher-numbered one -- which is
        // also what decides whose fetch fills a mosaic hold.
        let mut queue: Vec<(usize, i32, i32)> = Vec::with_capacity(128);
        let mut budget: i32 = if self.dispcnt & 0x20 != 0 { OBJ_BUDGET_HB } else { OBJ_BUDGET_FULL };
        let mut last_obj = 128usize;
        let one_d = self.dispcnt & 0x40 != 0;
        let bitmap_mode = (self.dispcnt & 7) >= 3;
        let mos_x = (self.mosaic >> 8) & 0xF;
        let mos_y = (self.mosaic >> 12) & 0xF;

        for i in 0..128 {
            let a0 = self.oam16(i * 8);
            let a1 = self.oam16(i * 8 + 2);
            let a2 = self.oam16(i * 8 + 4);

            let affine = a0 & 0x100 != 0;
            let double = a0 & 0x200 != 0;
            // Evaluating an OAM entry costs a couple of cycles even when the
            // object turns out to be disabled, off this line or off screen.
            macro_rules! skip_cost {
                () => {{
                    if self.dbg_budget == y as i32 {
                        println!("  obj{:3} a0={:04X} a1={:04X} skip cost=2 budget_after={}", i, a0, a1, budget - 2);
                    }
                    budget -= 2;
                    if budget < 0 {
                        last_obj = i;
                        break;
                    }
                    continue;
                }};
            }
            if !affine && double {
                skip_cost!(); // disabled
            }
            let mode = (a0 >> 10) & 3; // 0 normal,1 semi,2 window,3 prohibited
            let mosaic = a0 & 0x1000 != 0;
            let color256 = a0 & 0x2000 != 0;
            let shape = (a0 >> 14) & 3;
            let size = (a1 >> 14) & 3;

            let (w, h) = obj_size(shape, size);
            // A prohibited shape is drawn as an 8x8 object whatever its size
            // field says.
            let (w, h) = if w == 0 { (8usize, 8usize) } else { (w, h) };

            let bw = if double { w * 2 } else { w };
            let bh = if double { h * 2 } else { h };

            let oy = (a0 & 0xFF) as i32;
            let ox = ((a1 & 0x1FF) as i32) << 23 >> 23; // sign extend 9 bits

            let mut sy = y as i32 - oy;
            if sy < 0 {
                sy += 256;
            }
            if sy < 0 || sy >= bh as i32 {
                // also handle wrap: oy near 255
                let sy2 = y as i32 - (oy - 256);
                if sy2 >= 0 && sy2 < bh as i32 {
                    sy = sy2;
                } else {
                    skip_cost!();
                }
            }

            // Per-scanline OBJ cycle budget. The engine only walks the pixels
            // from the left screen edge onwards, so a sprite hanging off the
            // left costs just its visible part; one placed past the right edge
            // still costs the pixels beyond position 255.
            let draw_limit;
            let mut last_of_line = false;
            {
                let u = (a1 & 0x1FF) as i32;
                let n = if u < WIDTH as i32 {
                    bw as i32
                } else if u <= 256 {
                    (u + bw as i32 - 256).clamp(0, bw as i32)
                } else {
                    (u + bw as i32 - 512).max(0)
                };
                if n == 0 {
                    skip_cost!();
                }
                // A normal object walks two pixels per fetch, so an odd count
                // rounds up; a rotated one is charged per pixel.
                let c = if affine { 10 + 2 * n } else { (n + 1) & !1 };
                if self.dbg_budget == y as i32 {
                    println!(
                        "  obj{:3} a0={:04X} a1={:04X} cost={} budget_after={}",
                        i, a0, a1, c, budget - c
                    );
                }
                // An object needs a few cycles of setup before its first pixel
                // and then one cycle per pixel (two when rotated), so the one
                // the budget runs out on is drawn as far as the engine got.
                let k = if affine {
                    (budget - AFFINE_SETUP) / 2
                } else {
                    budget - NORMAL_SETUP
                };
                draw_limit = k.clamp(0, bw as i32);
                if budget - c < 0 {
                    last_of_line = true;
                    last_obj = i;
                }
                budget -= c;
            }

            queue.push((i, draw_limit, sy));
            if last_of_line {
                break;
            }
        }
        for idx in (0..queue.len()).rev() {
            let (i, draw_limit, sy) = queue[idx];
            self.draw_object(i, y, sy, draw_limit, one_d, bitmap_mode, mos_x, mos_y);
        }
        if self.dbg_budget == -2 {
            println!("line {} remaining={} stopped_at={}", y, budget, last_obj);
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn draw_object(
        &mut self,
        i: usize,
        y: usize,
        sy: i32,
        draw_limit: i32,
        one_d: bool,
        bitmap_mode: bool,
        mos_x: u16,
        mos_y: u16,
    ) {
        let a0 = self.oam16(i * 8);
        let a1 = self.oam16(i * 8 + 2);
        let a2 = self.oam16(i * 8 + 4);
        let affine = a0 & 0x100 != 0;
        let double = a0 & 0x200 != 0;
        let mode = (a0 >> 10) & 3;
        let mosaic = a0 & 0x1000 != 0;
        let color256 = a0 & 0x2000 != 0;
        let shape = (a0 >> 14) & 3;
        let size = (a1 >> 14) & 3;
        let (w, h) = obj_size(shape, size);
        let (w, h) = if w == 0 { (8usize, 8usize) } else { (w, h) };
        let bw = if double { w * 2 } else { w };
        let bh = if double { h * 2 } else { h };
        let _ = bh;
        let ox = ((a1 & 0x1FF) as i32) << 23 >> 23;
            let prio = ((a2 >> 10) & 3) as u8;
            let pal = ((a2 >> 12) & 0xF) as usize;
            let tile_num = (a2 & 0x3FF) as usize;

            let mut yy = sy;
            if mosaic && mos_y > 0 {
                // Vertical mosaic steps back to the block's first line, but never
                // past the sprite's own first line.
                let m = mos_y as i32 + 1;
                yy = sy - (y as i32) % m;
                if yy < 0 {
                    yy = 0;
                }
            }

            if affine {
                let param = ((a1 >> 9) & 0x1F) as usize;
                let pa = self.oam16(param * 32 + 6) as i16 as i32;
                let pb = self.oam16(param * 32 + 14) as i16 as i32;
                let pc = self.oam16(param * 32 + 22) as i16 as i32;
                let pd = self.oam16(param * 32 + 30) as i16 as i32;

                let walk0 = ox.max(0);
                let hw = (bw / 2) as i32;
                let hh = (bh / 2) as i32;
                let iy = yy - hh;
                let mh = if mosaic { mos_x as i32 + 1 } else { 1 };
                let mut held = Hold::Empty;
                for px in 0..bw as i32 {
                    let sx = ox + px;
                    if sx - walk0 >= draw_limit {
                        break;
                    }
                    if sx < 0 || sx >= WIDTH as i32 {
                        continue;
                    }
                    // Where the pixel reads from is its own position in the
                    // sprite, transformed; whether anything is drawn there is
                    // decided by that same position. Horizontal mosaic only
                    // changes the first: the position sampled at the start of
                    // each screen-aligned block is held for the whole block,
                    // and a block that starts outside the sprite holds nothing.
                    let ix = sx - ox - hw;
                    let otx = ((pa * ix + pb * iy) >> 8) + (w / 2) as i32;
                    let oty = ((pc * ix + pd * iy) >> 8) + (h / 2) as i32;
                    let inside = otx >= 0 && otx < w as i32 && oty >= 0 && oty < h as i32;
                    if mh > 1 && sx % mh == 0 {
                        held = Hold::Empty;
                    }
                    // Whether anything is drawn is decided by the pixel's own
                    // position in the sprite; mosaic only changes where it
                    // reads from.
                    if !inside {
                        continue;
                    }
                    let (tx, ty) = match held {
                        Hold::Transparent => continue,
                        Hold::Pos(p) => p,
                        Hold::Empty => (otx, oty),
                    };
                    let r = self.plot_obj_pixel(
                        sx as usize, tx as usize, ty as usize, w, tile_num, color256, one_d,
                        pal, prio, mode, bitmap_mode, mosaic, mos_x,
                    );
                    if mh > 1 && held == Hold::Empty {
                        held = match r {
                            ObjFetch::Blocked => Hold::Empty,
                            ObjFetch::Transparent => Hold::Transparent,
                            ObjFetch::Drew => Hold::Pos((otx, oty)),
                        };
                    }
                }
            } else {
                let walk0 = ox.max(0);
                let hflip = a1 & 0x1000 != 0;
                let vflip = a1 & 0x2000 != 0;
                let ty0 = if vflip { h as i32 - 1 - yy } else { yy };
                let mh = if mosaic { mos_x as i32 + 1 } else { 1 };
                let mut held = Hold::Empty;
                for px in 0..w as i32 {
                    let sx = ox + px;
                    if sx - walk0 >= draw_limit {
                        break;
                    }
                    if sx < 0 || sx >= WIDTH as i32 {
                        continue;
                    }
                    // Mosaic holds what the fetch at the start of the block
                    // found -- including that it was transparent. A pixel
                    // another object already owns is not fetched at all, so a
                    // block that starts hidden holds nothing and the pixels
                    // after it fetch for themselves.
                    if mh > 1 && sx % mh == 0 {
                        held = Hold::Empty;
                    }
                    let spx = match held {
                        Hold::Transparent => continue,
                        Hold::Pos((p, _)) => p,
                        Hold::Empty => px,
                    };
                    let tx0 = if hflip { w as i32 - 1 - spx } else { spx };
                    let r = self.plot_obj_pixel(
                        sx as usize, tx0 as usize, ty0 as usize, w, tile_num, color256, one_d,
                        pal, prio, mode, bitmap_mode, mosaic, mos_x,
                    );
                    if mh > 1 && held == Hold::Empty {
                        held = match r {
                            ObjFetch::Blocked => Hold::Empty,
                            ObjFetch::Transparent => Hold::Transparent,
                            ObjFetch::Drew => Hold::Pos((px, 0)),
                        };
                    }
                }
            }
    }

    /// A transparent pixel of an object still raises the priority the object
    /// layer reports for that pixel, so a later object with a worse priority
    /// cannot replace what is already there.
    #[inline]
    fn claim_obj_prio(&mut self, sx: usize, prio: u8, mode: u16) {
        if mode != 2 && self.obj[sx].prio > prio {
            self.obj[sx].prio = prio;
        }
    }

    #[allow(clippy::too_many_arguments)]
    #[inline]
    #[allow(dead_code)]
    fn plot_obj_pixel(
        &mut self,
        sx: usize,
        tx: usize,
        ty: usize,
        w: usize,
        tile_num: usize,
        color256: bool,
        one_d: bool,
        pal: usize,
        prio: u8,
        mode: u16,
        bitmap_mode: bool,
        mosaic: bool,
        mos_x: u16,
    ) -> ObjFetch {
        // mosaic horizontal handled by snapping sx source
        let _ = mosaic;
        let _ = mos_x;
        // A pixel another object has already won is not even fetched, which is
        // what stops it from refreshing the mosaic hold.
        if mode != 2 {
            let e = self.obj[sx];
            if e.color & 0x8000 != 0 && e.prio < prio {
                if self.dbg && (self.dbg_x..self.dbg_x + 24).contains(&sx) {
                    println!("  blocked sx={} tile={} prio={} by prio={} colour={:04X}", sx, tile_num, prio, e.prio, e.color);
                }
                return ObjFetch::Blocked;
            }
        }
        let tile_x = tx / 8;
        let tile_y = ty / 8;
        let in_x = tx % 8;
        let in_y = ty % 8;

        let base = 0x10000usize;
        let idx;
        if color256 {
            // 8bpp OBJ tiles are still addressed in 32-byte units; the tile
            // number is not rounded down.
            let t = obj_tile(tile_num, tile_x, tile_y, w, one_d, 2);
            let raw = t * 32 + in_y * 8 + in_x;
            // Data the object cannot read -- in a bitmap mode the first 16K of
            // object VRAM belongs to the frame buffer -- still counts as a
            // transparent pixel. The test is on the address the object asks
            // for, before it wraps into the 32K that is actually there.
            if bitmap_mode && raw < 0x4000 {
                self.claim_obj_prio(sx, prio, mode);
                return ObjFetch::Transparent;
            }
            let off = base + (raw & 0x7FFF);
            idx = self.vram[off] as usize;
            if idx == 0 {
                self.claim_obj_prio(sx, prio, mode);
                return ObjFetch::Transparent;
            }
        } else {
            let t = obj_tile(tile_num, tile_x, tile_y, w, one_d, 1);
            let raw = t * 32 + in_y * 4 + in_x / 2;
            if bitmap_mode && raw < 0x4000 {
                self.claim_obj_prio(sx, prio, mode);
                return ObjFetch::Transparent;
            }
            let off = base + (raw & 0x7FFF);
            let b = self.vram[off];
            let v = if in_x & 1 == 0 { b & 0xF } else { b >> 4 } as usize;
            if v == 0 {
                self.claim_obj_prio(sx, prio, mode);
                return ObjFetch::Transparent;
            }
            idx = pal * 16 + v;
        }

        if mode == 2 {
            if self.dbg && (self.dbg_x..self.dbg_x + 24).contains(&sx) {
                println!("  objwin sx={} tx={} ty={} tile={} idx={}", sx, tx, ty, tile_num, idx);
            }
            self.obj_win[sx] = true;
            return ObjFetch::Drew;
        }
        if self.dbg && (self.dbg_x..self.dbg_x + 24).contains(&sx) {
            println!(
                "  objpix sx={} tx={} ty={} tile={} prio={} mode={} idx={}",
                sx, tx, ty, tile_num, prio, mode, idx
            );
        }
        let color = if color256 {
            self.pram16(0x200 + idx * 2)
        } else {
            self.pram16(0x200 + idx * 2)
        };
        self.obj[sx] = ObjPixel {
            color: color | 0x8000,
            prio,
            semi: mode == 1,
        };
        ObjFetch::Drew
    }

    fn compose(&mut self, y: usize, active: &[bool; 4], x0: usize, x1: usize) {
        let backdrop = self.pram16(0);
        if self.dbg {
            for x in self.dbg_x..self.dbg_x + 8 {
                println!(
                    "  x={} bg0={:04X} bg1={:04X} bg2={:04X} bg3={:04X} obj={:04X}/{} win={:02X}",
                    x, self.bg_line[0][x], self.bg_line[1][x], self.bg_line[2][x],
                    self.bg_line[3][x], self.obj[x].color, self.obj[x].prio, self.win_mask[x]
                );
            }
            println!(
                "  active={:?} bgcnt={:04X?} hofs={:?} vofs={:?}",
                active, self.bgcnt, self.bghofs, self.bgvofs
            );
            println!(
                "compose: dispcnt={:04X} bldcnt={:04X} bldalpha={:04X} bldy={:04X} mosaic={:04X} winin={:04X} winout={:04X} w0h={:04X} w1h={:04X} w0v={:04X} w1v={:04X} bd={:04X}",
                self.dispcnt, self.bldcnt, self.bldalpha, self.bldy, self.mosaic, self.winin, self.winout, self.win_h[0], self.win_h[1], self.win_v[0], self.win_v[1], backdrop
            );
        }
        let bldcnt = self.bldcnt;
        let blend_mode = (bldcnt >> 6) & 3;
        let eva = (self.bldalpha & 0x1F).min(16) as u32;
        let evb = ((self.bldalpha >> 8) & 0x1F).min(16) as u32;
        let evy = (self.bldy & 0x1F).min(16) as u32;

        let base = y * WIDTH;
        for x in x0..x1 {
            let wm = self.win_mask[x];
            // find top two layers
            let mut top_color = backdrop;
            let mut top_layer = LAYER_BD;
            let mut sec_color = backdrop;
            let mut sec_layer = LAYER_BD;
            let mut found = 0;

            'outer: for prio in 0..4u8 {
                // OBJ first at this priority
                let o = self.obj[x];
                if o.color & 0x8000 != 0 && o.prio == prio && (wm & 0x10) != 0 {
                    if found == 0 {
                        top_color = o.color & 0x7FFF;
                        top_layer = LAYER_OBJ;
                        found = 1;
                    } else {
                        sec_color = o.color & 0x7FFF;
                        sec_layer = LAYER_OBJ;
                        found = 2;
                        break 'outer;
                    }
                }
                for bg in 0..4usize {
                    if !active[bg] {
                        continue;
                    }
                    if (wm & (1 << bg)) == 0 {
                        continue;
                    }
                    if (self.bgcnt[bg] & 3) as u8 != prio {
                        continue;
                    }
                    let c = self.bg_line[bg][x];
                    if c & 0x8000 == 0 {
                        continue;
                    }
                    if found == 0 {
                        top_color = c & 0x7FFF;
                        top_layer = LAYER_BG0 + bg as u8;
                        found = 1;
                    } else {
                        sec_color = c & 0x7FFF;
                        sec_layer = LAYER_BG0 + bg as u8;
                        found = 2;
                        break 'outer;
                    }
                }
            }
            let _ = sec_layer;

            let obj_semi = top_layer == LAYER_OBJ && self.obj[x].semi;
            let win_blend_ok = (wm & 0x20) != 0;

            let first_target = (bldcnt & (1 << top_layer)) != 0;
            let second_target = if found >= 2 {
                (bldcnt & (1 << (8 + sec_layer as u16))) != 0
            } else {
                (bldcnt & (1 << (8 + LAYER_BD as u16))) != 0
            };
            let sec_c = if found >= 2 { sec_color } else { backdrop };

            let out;
            if obj_semi && second_target && found >= 1 {
                out = blend_alpha(top_color, sec_c, eva, evb);
            } else if win_blend_ok && blend_mode != 0 && first_target {
                match blend_mode {
                    1 => {
                        if second_target {
                            out = blend_alpha(top_color, sec_c, eva, evb);
                        } else {
                            out = top_color;
                        }
                    }
                    2 => out = brighten(top_color, evy),
                    _ => out = darken(top_color, evy),
                }
            } else {
                out = top_color;
            }
            self.framebuffer[base + x] = rgb555_to_rgba(out);
        }

        if self.green_swap & 1 != 0 {
            let mut x = 0;
            while x + 1 < WIDTH {
                let a = self.framebuffer[base + x];
                let b = self.framebuffer[base + x + 1];
                let ga = a & 0x0000_FF00;
                let gb = b & 0x0000_FF00;
                self.framebuffer[base + x] = (a & !0x0000_FF00) | gb;
                self.framebuffer[base + x + 1] = (b & !0x0000_FF00) | ga;
                x += 2;
            }
        }
    }
}

#[inline]
fn blend_alpha(a: u16, b: u16, eva: u32, evb: u32) -> u16 {
    let ar = (a & 0x1F) as u32;
    let ag = ((a >> 5) & 0x1F) as u32;
    let ab = ((a >> 10) & 0x1F) as u32;
    let br = (b & 0x1F) as u32;
    let bg = ((b >> 5) & 0x1F) as u32;
    let bb = ((b >> 10) & 0x1F) as u32;
    let r = ((ar * eva + br * evb) >> 4).min(31);
    let g = ((ag * eva + bg * evb) >> 4).min(31);
    let bl = ((ab * eva + bb * evb) >> 4).min(31);
    (r | (g << 5) | (bl << 10)) as u16
}

#[inline]
fn brighten(a: u16, evy: u32) -> u16 {
    let ar = (a & 0x1F) as u32;
    let ag = ((a >> 5) & 0x1F) as u32;
    let ab = ((a >> 10) & 0x1F) as u32;
    let r = ar + (((31 - ar) * evy) >> 4);
    let g = ag + (((31 - ag) * evy) >> 4);
    let b = ab + (((31 - ab) * evy) >> 4);
    (r | (g << 5) | (b << 10)) as u16
}

#[inline]
fn darken(a: u16, evy: u32) -> u16 {
    let k = 16 - evy;
    let ar = (a & 0x1F) as u32;
    let ag = ((a >> 5) & 0x1F) as u32;
    let ab = ((a >> 10) & 0x1F) as u32;
    let r = (ar * k) >> 4;
    let g = (ag * k) >> 4;
    let b = (ab * k) >> 4;
    (r | (g << 5) | (b << 10)) as u16
}

pub fn obj_size(shape: u16, size: u16) -> (usize, usize) {
    match (shape, size) {
        (0, 0) => (8, 8),
        (0, 1) => (16, 16),
        (0, 2) => (32, 32),
        (0, 3) => (64, 64),
        (1, 0) => (16, 8),
        (1, 1) => (32, 8),
        (1, 2) => (32, 16),
        (1, 3) => (64, 32),
        (2, 0) => (8, 16),
        (2, 1) => (8, 32),
        (2, 2) => (16, 32),
        (2, 3) => (32, 64),
        // shape 3 is a prohibited encoding; the reference draws nothing
        _ => (0, 0),
    }
}
