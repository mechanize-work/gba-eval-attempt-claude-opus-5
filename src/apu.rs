// GBA APU: 4 PSG channels + 2 DMA FIFO channels.

pub const MAX_PAIRS: usize = 2046;
/// Length/sweep sequencer step period: 512 Hz as on a Game Boy.
pub const SEQ_PERIOD: i64 = 32768;
/// sequencer phase offset at power-on, in CPU cycles
pub const SEQ_PHASE: u32 = 0;

/// cycles of silence before the first audio sample is emitted after reset
pub const AUDIO_START_DELAY: u32 = 184;
/// The reference's stream starts two samples before that: with the ring model
/// below, that is what lines the very first samples up with it
/// (`probe/genrace.py`, which plays from the first cycles after power-on).
pub const AUDIO_START_LEAD: i64 = 2 * 512;
/// The reference's output lags the state the emulator has: its sample for a
/// given point in time reflects the machine this many cycles later, which is
/// why every channel used to need a "lead" of about the same size.
pub const OUTPUT_DELAY: u32 = 870;
/// DC-blocking high pass corner frequency used by the reference emulator.
pub const HP_CUTOFF_HZ: f64 = 20.0;
/// The reference's square channels start their first period this many cycles early.
pub const PSG_LEAD: i32 = -270;
/// Same idea for the wave and noise channels (measured separately).
pub const WAVE_LEAD: i32 = 848 - OUTPUT_DELAY as i32;
/// The reference's noise LFSR is this many cycles further along at trigger
/// time (rounded up to a whole LFSR step).
pub const NOISE_LEAD: i32 = 630;
pub const NOISE_CLK: i32 = 4;
/// The reference's PSG channels start their first period this many cycles
/// ahead of a naive model.


fn hp_coeff(rate: u32) -> f64 {
    (-2.0 * core::f64::consts::PI * HP_CUTOFF_HZ / rate as f64).exp()
}

const DUTY: [[u8; 8]; 4] = [
    [0, 0, 0, 0, 0, 0, 0, 1],
    [1, 0, 0, 0, 0, 0, 0, 1],
    [1, 0, 0, 0, 0, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 0],
];

#[derive(Clone)]
pub struct Square {
    /// how coarsely the reference's APU advances, in cycles
    pub quantum: i32,
    pub has_sweep: bool,
    // registers
    pub sweep_shift: u8,
    pub sweep_neg: bool,
    pub sweep_period: u8,
    pub duty: u8,
    pub length_load: u8,
    pub env_init: u8,
    pub env_add: bool,
    pub env_period: u8,
    pub freq: u16,
    pub length_en: bool,
    // state
    pub enabled: bool,
    pub dac_on: bool,
    pub timer: i32,
    pub duty_pos: u8,
    pub length: u16,
    pub env_vol: u8,
    pub env_timer: u8,
    pub sweep_timer: u8,
    pub sweep_enable: bool,
    pub sweep_shadow: u16,
    pub sweep_neg_used: bool,
    /// the reference emulator outputs silence for the duty step in which the
    /// channel is triggered
    pub first_step: bool,
    /// output level, latched when the duty output bit toggles: an envelope step
    /// part-way through a high or low phase does not change the level
    pub level: u8,
    pub last_bit: bool,
}

impl Default for Square {
    fn default() -> Self {
        Square::blank()
    }
}

impl Square {
    fn blank() -> Self {
        // every field zero; `lead` is filled in by Default
        Square {
            quantum: 1,
            has_sweep: false,
            sweep_shift: 0,
            sweep_neg: false,
            sweep_period: 0,
            duty: 0,
            length_load: 0,
            env_init: 0,
            env_add: false,
            env_period: 0,
            freq: 0,
            length_en: false,
            enabled: false,
            dac_on: false,
            timer: 0,
            duty_pos: 0,
            length: 0,
            env_vol: 0,
            env_timer: 0,
            sweep_timer: 0,
            sweep_enable: false,
            sweep_shadow: 0,
            sweep_neg_used: false,
            first_step: false,
            level: 0,
            last_bit: false,
        }
    }

    fn trigger(&mut self, now: u64, lead: i32) {
        let _ = &self.quantum;
        self.enabled = true;
        self.first_step = true;
        self.level = 0;
        self.last_bit = false;
        if self.length == 0 {
            self.length = 64;
        }
        // The channel behaves as if it had been triggered a fixed number of
        // cycles earlier. `p` is the duty *step* period, so with a short period
        // that head start runs into the following steps.
        let p = ((2048 - self.freq as i32) * 16).max(1);
        // The reference only advances its APU on a grid, so a trigger takes
        // effect at the next grid point rather than exactly when it happens.
        let q = self.quantum.max(1) as u64;
        let delay = ((q - now % q) % q) as i32;
        // The trigger lands half a duty step into the period on top of the
        // fixed offset; `p / 64` is that half step.
        let eff = p / 64 + lead - delay;
        if eff < 0 {
            // a negative lead means the trigger takes effect that much later
            self.duty_pos = 0;
            self.timer = p - eff;
        } else {
            let eff = eff % (p * 8);
            self.duty_pos = ((eff / p) & 7) as u8;
            self.timer = p - eff % p;
        }

        self.env_vol = self.env_init;
        self.env_timer = if self.env_period == 0 { 8 } else { self.env_period };
        if self.has_sweep {
            self.sweep_shadow = self.freq;
            self.sweep_timer = if self.sweep_period == 0 { 8 } else { self.sweep_period };
            self.sweep_enable = self.sweep_period != 0 || self.sweep_shift != 0;
            self.sweep_neg_used = false;
            if self.sweep_shift != 0 {
                self.sweep_calc();
            }
        }
        if !self.dac_on {
            self.enabled = false;
        }
    }

    fn sweep_calc(&mut self) -> u16 {
        let delta = self.sweep_shadow >> self.sweep_shift;
        let new = if self.sweep_neg {
            self.sweep_neg_used = true;
            self.sweep_shadow.wrapping_sub(delta)
        } else {
            self.sweep_shadow.wrapping_add(delta)
        };
        if new > 2047 && !self.sweep_neg {
            self.enabled = false;
        }
        new
    }

    fn tick(&mut self, cycles: i32) {
        if !self.enabled {
            return;
        }
        if self.timer <= 0 {
            self.timer = ((2048 - self.freq as i32) * 16).max(1);
        }
        self.timer -= cycles;
        while self.timer <= 0 {
            self.timer += ((2048 - self.freq as i32) * 16).max(1);
            self.duty_pos = (self.duty_pos + 1) & 7;
            self.first_step = false;
            let bit = DUTY[self.duty as usize][self.duty_pos as usize] != 0;
            if bit != self.last_bit {
                self.last_bit = bit;
                self.level = if bit { self.env_vol } else { 0 };
            }
        }
    }

    fn output(&self) -> u8 {
        // An envelope step to zero silences the channel straight away, while any
        // other volume change waits for the next duty edge.
        if !self.enabled || !self.dac_on || self.first_step {
            return 0;
        }
        self.level
    }

    fn length_tick(&mut self) {
        if self.length_en && self.length > 0 {
            self.length -= 1;
            if self.length == 0 {
                self.enabled = false;
            }
        }
    }

    fn env_tick(&mut self) {
        if self.env_period == 0 {
            return;
        }
        if self.env_timer > 0 {
            self.env_timer -= 1;
        }
        if self.env_timer == 0 {
            self.env_timer = self.env_period;
            if self.env_add {
                if self.env_vol < 15 {
                    self.env_vol += 1;
                }
            } else if self.env_vol > 0 {
                self.env_vol -= 1;
            }
        }
    }

    fn sweep_tick(&mut self) {
        if !self.has_sweep {
            return;
        }
        if self.sweep_timer > 0 {
            self.sweep_timer -= 1;
        }
        if self.sweep_timer == 0 {
            self.sweep_timer = if self.sweep_period == 0 { 8 } else { self.sweep_period };
            if self.sweep_enable && self.sweep_period != 0 {
                let new = self.sweep_calc();
                if new <= 2047 && self.sweep_shift != 0 {
                    self.sweep_shadow = new;
                    self.freq = new;
                    self.sweep_calc();
                }
            }
        }
    }
}

#[derive(Clone)]
pub struct Wave {
    pub dac_on: bool,
    pub dimension: bool,
    pub bank: u8,
    pub volume: u8,
    pub force_vol: bool,
    pub freq: u16,
    pub length_en: bool,
    pub length_load: u8,
    pub enabled: bool,
    pub timer: i32,
    pub pos: u8,
    pub length: u16,
    pub ram: [u8; 32],
    pub sample: u8,
    pub first_step: bool,
}

impl Default for Wave {
    fn default() -> Self {
        Wave {
            dac_on: false,
            dimension: false,
            bank: 0,
            volume: 0,
            force_vol: false,
            freq: 0,
            length_en: false,
            length_load: 0,
            enabled: false,
            timer: 0,
            pos: 0,
            length: 0,
            ram: [0; 32],
            sample: 0,
            first_step: false,
        }
    }
}

impl Wave {
    fn trigger(&mut self) {
        self.enabled = true;
        if self.length == 0 {
            self.length = 256;
        }
        self.timer = ((2048 - self.freq as i32) * 8 - WAVE_LEAD).max(1);
        self.pos = 0;
        self.first_step = true;
        if !self.dac_on {
            self.enabled = false;
        }
    }
    fn tick(&mut self, cycles: i32) {
        if !self.enabled {
            return;
        }
        self.timer -= cycles;
        while self.timer <= 0 {
            self.timer += ((2048 - self.freq as i32) * 8).max(1);
            let total = if self.dimension { 64 } else { 32 };
            self.pos = (self.pos + 1) % total;
            self.first_step = false;
        }
    }
    fn output(&self) -> u8 {
        if !self.enabled || !self.dac_on || self.first_step {
            return 0;
        }
        let idx = if self.dimension {
            (self.bank as usize * 32 + self.pos as usize) % 64
        } else {
            self.bank as usize * 32 + self.pos as usize
        };
        let byte = self.ram[(idx / 2) & 31];
        let s = if idx & 1 == 0 { byte >> 4 } else { byte & 0xF };
        if self.force_vol {
            (s as u16 * 3 / 4) as u8
        } else {
            match self.volume {
                0 => 0,
                1 => s,
                2 => s >> 1,
                _ => s >> 2,
            }
        }
    }
    fn length_tick(&mut self) {
        if self.length_en && self.length > 0 {
            self.length -= 1;
            if self.length == 0 {
                self.enabled = false;
            }
        }
    }
}

#[derive(Clone, Default)]
pub struct Noise {
    /// cycles the trigger behaves as if it had happened earlier
    pub lead: i32,
    pub env_init: u8,
    pub env_add: bool,
    pub env_period: u8,
    pub shift: u8,
    pub width7: bool,
    pub divisor: u8,
    pub length_en: bool,
    pub length_load: u8,
    pub enabled: bool,
    pub dac_on: bool,
    pub timer: i32,
    pub lfsr: u16,
    pub length: u16,
    pub env_vol: u8,
    pub env_timer: u8,
    pub first_step: bool,
    /// output level, latched when the LFSR advances
    pub level: u8,
    pub last_bit: bool,
}

impl Noise {
    fn period(&self) -> i32 {
        let d = if self.divisor == 0 {
            8
        } else {
            self.divisor as i32 * 16
        };
        (d << self.shift as i32) * NOISE_CLK
    }
    fn trigger(&mut self) {
        self.enabled = true;
        if self.length == 0 {
            self.length = 64;
        }
        self.lfsr = 0x7FFF;
        // Like the square channels, the trigger behaves as if it had happened a
        // fixed number of cycles earlier: whole shift periods advance the LFSR
        // and the remainder lands part-way through the current one.
        let p = self.period().max(1);
        // Same shape as the square channels: whole shift periods of the head
        // start advance the LFSR, the remainder lands inside the current one.
        let eff = self.lead + p / 4;
        if eff >= 0 {
            for _ in 0..(eff / p) {
                self.step_lfsr();
            }
            self.timer = p - eff % p;
        } else {
            self.timer = p - eff;
        }
        self.env_vol = self.env_init;
        self.env_timer = if self.env_period == 0 { 8 } else { self.env_period };
        if !self.dac_on {
            self.enabled = false;
        }
    }
    fn step_lfsr(&mut self) {
        let b = (self.lfsr ^ (self.lfsr >> 1)) & 1;
        self.lfsr >>= 1;
        self.lfsr |= b << 14;
        if self.width7 {
            self.lfsr = (self.lfsr & !0x40) | (b << 6);
        }
    }

    fn tick(&mut self, cycles: i32) {
        if !self.enabled {
            return;
        }
        if self.shift >= 14 {
            return;
        }
        self.timer -= cycles;
        let p = self.period().max(1);
        while self.timer <= 0 {
            self.timer += p;
            self.step_lfsr();
            let bit = self.lfsr & 1 == 0;
            if bit != self.last_bit {
                self.last_bit = bit;
                self.level = if bit { self.env_vol } else { 0 };
            }
        }
    }
    fn output(&self) -> u8 {
        if !self.enabled || !self.dac_on {
            return 0;
        }
        self.level
    }
    fn length_tick(&mut self) {
        if self.length_en && self.length > 0 {
            self.length -= 1;
            if self.length == 0 {
                self.enabled = false;
            }
        }
    }
    fn env_tick(&mut self) {
        if self.env_period == 0 {
            return;
        }
        if self.env_timer > 0 {
            self.env_timer -= 1;
        }
        if self.env_timer == 0 {
            self.env_timer = self.env_period;
            if self.env_add {
                if self.env_vol < 15 {
                    self.env_vol += 1;
                }
            } else if self.env_vol > 0 {
                self.env_vol -= 1;
            }
        }
    }
}

#[derive(Clone)]
pub struct Fifo {
    pub buf: [i8; 32],
    pub head: usize,
    pub count: usize,
    pub cur: i8,
}

impl Default for Fifo {
    fn default() -> Self {
        Fifo {
            buf: [0; 32],
            head: 0,
            count: 0,
            cur: 0,
        }
    }
}

impl Fifo {
    pub fn push(&mut self, v: i8) {
        if self.count < 32 {
            let t = (self.head + self.count) & 31;
            self.buf[t] = v;
            self.count += 1;
        }
    }
    /// A pop with nothing queued keeps playing the sample that is already
    /// there rather than dropping to silence.
    pub fn pop(&mut self) {
        if self.count > 0 {
            self.cur = self.buf[self.head];
            self.head = (self.head + 1) & 31;
            self.count -= 1;
        }
    }
    /// A FIFO reset drops the queued bytes but not the sample being played:
    /// the reference holds the last one until new data arrives.
    pub fn clear(&mut self) {
        self.head = 0;
        self.count = 0;
    }
}

pub struct Apu {
    pub dbg_pops: u64,
    pub sample_index: u64,
    pub dbg_aud: u64,
    pub dbg_nonzero_out: u64,
    pub dbg_nonzero: u64,
    pub ch1: Square,
    pub ch2: Square,
    pub ch3: Wave,
    pub ch4: Noise,
    pub fifo: [Fifo; 2],

    pub soundcnt_l: u16,
    pub soundcnt_h: u16,
    pub master_en: bool,
    pub soundbias: u16,

    /// frame-sequencer phase; starts behind zero so the sequencer lines up with
    /// the reference (measured 14336 cycles)
    pub seq_counter: i64,
    /// calibration knob for the frame sequencer's phase
    pub seq_phase_adj: i64,
    /// calibration knob: extra cycles the output lags the emulated state
    pub out_delay_adj: i64,
    pub seq_step: u8,
    pub sample_counter: i64,
    /// cycles since power-on, so a channel trigger can see where the shared
    /// frequency divider is
    pub now: u64,
    /// calibration knob for where a square trigger lands in its period
    pub psg_lead: i32,
    pub psg_quantum: i32,

    pub buffer: Vec<i16>,
    pub resolution: u32,
    /// 1-pole DC blocker state (matches the reference's 20 Hz high pass)
    pub hp_prev_in: [f64; 2],
    pub hp_prev_out: [f64; 2],
    hp_r: f64,
}

impl Apu {
    pub fn new() -> Self {
        Apu {
            dbg_pops: 0,
            sample_index: 0,
            dbg_aud: 0,
            dbg_nonzero_out: 0,
            dbg_nonzero: 0,
            ch1: Square {
                has_sweep: true,
                ..Default::default()
            },
            ch2: Square::default(),
            ch3: Wave::default(),
            ch4: Noise { lead: NOISE_LEAD, ..Default::default() },
            fifo: [Fifo::default(), Fifo::default()],
            soundcnt_l: 0,
            soundcnt_h: 0,
            master_en: false,
            soundbias: 0x200,
            seq_counter: -(SEQ_PHASE as i64),
            seq_phase_adj: 0,
            out_delay_adj: 0,
            seq_step: 0,
            sample_counter: -((AUDIO_START_DELAY + OUTPUT_DELAY) as i64) + AUDIO_START_LEAD,
            now: 0,
            psg_lead: PSG_LEAD,
            psg_quantum: 1,
            buffer: Vec::with_capacity(4096),
            resolution: 0,
            hp_prev_in: [0.0; 2],
            hp_prev_out: [0.0; 2],
            hp_r: hp_coeff(32768),
        }
    }

    pub fn reset(&mut self) {
        let buf = std::mem::take(&mut self.buffer);
        let (lead, quantum, seqadj, nlead, odadj) =
            (self.psg_lead, self.psg_quantum, self.seq_phase_adj, self.ch4.lead, self.out_delay_adj);
        *self = Apu::new();
        self.psg_lead = lead;
        self.psg_quantum = quantum;
        self.seq_phase_adj = seqadj;
        self.ch4.lead = nlead;
        self.out_delay_adj = odadj;
        self.sample_counter -= odadj;
        self.seq_counter = -(SEQ_PHASE as i64) - seqadj;
        self.buffer = buf;
        self.buffer.clear();
    }

    pub fn sample_period(&self) -> u32 {
        512 >> self.resolution
    }

    /// Cycles until the next output sample is latched.
    pub fn cycles_to_next_sample(&self) -> u32 {
        let p = self.sample_period() as i64;
        let left = p - self.sample_counter;
        if left <= 0 {
            1
        } else {
            left as u32
        }
    }

    pub fn rate(&self) -> u32 {
        32768 << self.resolution
    }

    /// Advance APU by `cycles` CPU cycles, generating samples.
    ///
    /// The window is split at frame-sequencer ticks so that an envelope step
    /// lands after the waveform advance that precedes it: a channel latches its
    /// output level when its position advances, so the order is audible.
    pub fn step(&mut self, cycles: u32) {
        self.now += cycles as u64;
        let mut rem = cycles;
        while rem > 0 {
            let to_seq = (SEQ_PERIOD - self.seq_counter).max(1) as u32;
            let n = rem.min(to_seq);
            self.seq_counter += n as i64;
            let c = n as i32;
            if self.master_en {
                self.ch1.tick(c);
                self.ch2.tick(c);
                self.ch3.tick(c);
                self.ch4.tick(c);
            }
            let period = self.sample_period() as i64;
            self.sample_counter += n as i64;
            while self.sample_counter >= period {
                self.sample_counter -= period;
                self.gen_sample();
            }
            if self.seq_counter >= SEQ_PERIOD {
                self.seq_counter -= SEQ_PERIOD;
                self.seq_tick();
            }
            rem -= n;
        }
    }

    fn seq_tick(&mut self) {
        match self.seq_step {
            0 | 4 => {
                self.ch1.length_tick();
                self.ch2.length_tick();
                self.ch3.length_tick();
                self.ch4.length_tick();
            }
            2 | 6 => {
                self.ch1.length_tick();
                self.ch2.length_tick();
                self.ch3.length_tick();
                self.ch4.length_tick();
                self.ch1.sweep_tick();
            }
            3 => {
                // the reference steps the envelope on sequencer step 3
                self.ch1.env_tick();
                self.ch2.env_tick();
                self.ch4.env_tick();
            }
            _ => {}
        }
        self.seq_step = (self.seq_step + 1) & 7;
    }

    fn gen_sample(&mut self) {
        self.sample_index += 1;
        let mut l: i32 = 0;
        let mut r: i32 = 0;

        if self.master_en {
            let o1 = self.ch1.output() as i32;
            let o2 = self.ch2.output() as i32;
            let o3 = self.ch3.output() as i32;
            let o4 = self.ch4.output() as i32;
            if self.dbg_aud != 0
                && self.sample_index >= self.dbg_aud
                && self.sample_index <= self.dbg_aud + 24
            {
                eprintln!("  ch {} {} {} {} fifo {} {} cnt_l={:04X} cnt_h={:04X}",
                    o1, o2, o3, o4, self.fifo[0].cur, self.fifo[1].cur,
                    self.soundcnt_l, self.soundcnt_h);
            }
            let outs = [o1, o2, o3, o4];
            let cl = self.soundcnt_l;
            let mut sl = 0i32;
            let mut sr = 0i32;
            for i in 0..4 {
                if cl & (1 << (12 + i)) != 0 {
                    sl += outs[i];
                }
                if cl & (1 << (8 + i)) != 0 {
                    sr += outs[i];
                }
            }
            let vol_l = ((cl >> 4) & 7) as i32;
            let vol_r = (cl & 7) as i32;
            sl = sl * (vol_l + 1);
            sr = sr * (vol_r + 1);
            let ratio = match self.soundcnt_h & 3 {
                0 => 1,
                1 => 2,
                _ => 4,
            };
            // full scale: 15*8*4 = 480 per channel -> /2 -> 240 (~0x100 span)
            sl = (sl * ratio) >> 1;
            sr = (sr * ratio) >> 1;
            l += sl;
            r += sr;

            // FIFO
            for ch in 0..2 {
                let s = self.fifo[ch].cur as i32;
                let vol_bit = if ch == 0 { 2 } else { 3 };
                let shift = if self.soundcnt_h & (1 << vol_bit) != 0 {
                    2
                } else {
                    1
                };
                let base = 8 + ch * 4;
                if self.soundcnt_h & (1 << (base + 1)) != 0 {
                    l += s << shift;
                }
                if self.soundcnt_h & (1 << base) != 0 {
                    r += s << shift;
                }
            }
        }

        let bias = (self.soundbias & 0x3FE) as i32;
        let mut lo = l + bias;
        let mut ro = r + bias;
        if lo < 0 {
            lo = 0;
        }
        if lo > 0x3FF {
            lo = 0x3FF;
        }
        if ro < 0 {
            ro = 0;
        }
        if ro > 0x3FF {
            ro = 0x3FF;
        }
        let lo = ((lo - bias) << 5) as f64;
        let ro = ((ro - bias) << 5) as f64;
        if self.dbg_aud == 3 && self.sample_index < 8 {
            eprintln!("sample {} l={} lo={} prev_in={} prev_out={}", self.sample_index, l, lo, self.hp_prev_in[0], self.hp_prev_out[0]);
        }
        let yl = self.hp_r * (self.hp_prev_out[0] + lo - self.hp_prev_in[0]);
        let yr = self.hp_r * (self.hp_prev_out[1] + ro - self.hp_prev_in[1]);
        self.hp_prev_in = [lo, ro];
        self.hp_prev_out = [yl, yr];
        if yl != 0.0 || yr != 0.0 {
            self.dbg_nonzero_out += 1;
        }
        let (sl, sr) = (yl.clamp(-32768.0, 32767.0) as i16, yr.clamp(-32768.0, 32767.0) as i16);
        // The reference's ring holds 2048 pairs: once it is full the newest
        // sample keeps replacing the last one, so the host still sees the
        // start of the stream and, at the end of it, the sample of the moment.
        if self.buffer.len() >= MAX_PAIRS * 2 {
            let n = self.buffer.len();
            self.buffer[n - 2] = sl;
            self.buffer[n - 1] = sr;
        } else {
            self.buffer.push(sl);
            self.buffer.push(sr);
        }

    }

    // ---- register access ----
    pub fn read_reg(&self, addr: u32) -> u8 {
        match addr {
            0x60 => (self.ch1.sweep_shift) | ((self.ch1.sweep_neg as u8) << 3) | (self.ch1.sweep_period << 4),
            0x61 => 0,
            0x62 => self.ch1.duty << 6,
            0x63 => {
                (self.ch1.env_period) | ((self.ch1.env_add as u8) << 3) | (self.ch1.env_init << 4)
            }
            0x64 => 0,
            0x65 => (self.ch1.length_en as u8) << 6,
            0x68 => self.ch2.duty << 6,
            0x69 => {
                (self.ch2.env_period) | ((self.ch2.env_add as u8) << 3) | (self.ch2.env_init << 4)
            }
            0x6C => 0,
            0x6D => (self.ch2.length_en as u8) << 6,
            0x70 => {
                ((self.ch3.dimension as u8) << 5)
                    | (self.ch3.bank << 6)
                    | ((self.ch3.dac_on as u8) << 7)
            }
            0x71 => 0,
            0x72 => 0,
            0x73 => (self.ch3.volume << 5) | ((self.ch3.force_vol as u8) << 7),
            0x74 => 0,
            0x75 => (self.ch3.length_en as u8) << 6,
            0x78 => 0,
            0x79 => {
                (self.ch4.env_period) | ((self.ch4.env_add as u8) << 3) | (self.ch4.env_init << 4)
            }
            0x7C => {
                self.ch4.divisor | ((self.ch4.width7 as u8) << 3) | (self.ch4.shift << 4)
            }
            0x7D => (self.ch4.length_en as u8) << 6,
            0x80 => (self.soundcnt_l & 0xFF) as u8,
            0x81 => (self.soundcnt_l >> 8) as u8,
            0x82 => (self.soundcnt_h & 0xFF) as u8,
            0x83 => ((self.soundcnt_h >> 8) & 0x77) as u8,
            0x84 => {
                ((self.master_en as u8) << 7)
                    | (self.ch1.enabled as u8)
                    | ((self.ch2.enabled as u8) << 1)
                    | ((self.ch3.enabled as u8) << 2)
                    | ((self.ch4.enabled as u8) << 3)
            }
            0x88 => (self.soundbias & 0xFF) as u8,
            0x89 => (self.soundbias >> 8) as u8,
            0x90..=0x9F => {
                let bank = if self.ch3.bank == 0 { 1 } else { 0 };
                self.ch3.ram[bank * 16 + (addr as usize - 0x90)]
            }
            _ => 0,
        }
    }

    pub fn write_reg(&mut self, addr: u32, v: u8) {
        // While the master enable is clear the PSG registers (60h-81h) ignore
        // writes, but SOUNDCNT_H/X/BIAS stay writable.
        if !self.master_en && addr < 0x82 {
            return;
        }
        match addr {
            0x60 => {
                self.ch1.sweep_shift = v & 7;
                self.ch1.sweep_neg = v & 8 != 0;
                self.ch1.sweep_period = (v >> 4) & 7;
                if !self.ch1.sweep_neg && self.ch1.sweep_neg_used {
                    self.ch1.enabled = false;
                }
            }
            0x62 => {
                self.ch1.length_load = v & 0x3F;
                self.ch1.length = 64 - (v & 0x3F) as u16;
                self.ch1.duty = (v >> 6) & 3;
            }
            0x63 => {
                self.ch1.env_period = v & 7;
                self.ch1.env_add = v & 8 != 0;
                self.ch1.env_init = (v >> 4) & 0xF;
                self.ch1.dac_on = v & 0xF8 != 0;
                if !self.ch1.dac_on {
                    self.ch1.enabled = false;
                }
            }
            0x64 => {
                self.ch1.freq = (self.ch1.freq & 0x700) | v as u16;
            }
            0x65 => {
                self.ch1.freq = (self.ch1.freq & 0xFF) | (((v & 7) as u16) << 8);
                self.ch1.length_en = v & 0x40 != 0;
                if v & 0x80 != 0 {
                    let (now, lead, q) = (self.now, self.psg_lead, self.psg_quantum);
                    self.ch1.quantum = q;
                    self.ch1.trigger(now, lead);
                }
            }
            0x68 => {
                self.ch2.length_load = v & 0x3F;
                self.ch2.length = 64 - (v & 0x3F) as u16;
                self.ch2.duty = (v >> 6) & 3;
            }
            0x69 => {
                self.ch2.env_period = v & 7;
                self.ch2.env_add = v & 8 != 0;
                self.ch2.env_init = (v >> 4) & 0xF;
                self.ch2.dac_on = v & 0xF8 != 0;
                if !self.ch2.dac_on {
                    self.ch2.enabled = false;
                }
            }
            0x6C => {
                self.ch2.freq = (self.ch2.freq & 0x700) | v as u16;
            }
            0x6D => {
                self.ch2.freq = (self.ch2.freq & 0xFF) | (((v & 7) as u16) << 8);
                self.ch2.length_en = v & 0x40 != 0;
                if v & 0x80 != 0 {
                    let (now, lead, q) = (self.now, self.psg_lead, self.psg_quantum);
                    self.ch2.quantum = q;
                    self.ch2.trigger(now, lead);
                }
            }
            0x70 => {
                self.ch3.dimension = v & 0x20 != 0;
                self.ch3.bank = (v >> 6) & 1;
                self.ch3.dac_on = v & 0x80 != 0;
                if !self.ch3.dac_on {
                    self.ch3.enabled = false;
                }
            }
            0x72 => {
                self.ch3.length_load = v;
                self.ch3.length = 256 - v as u16;
            }
            0x73 => {
                self.ch3.volume = (v >> 5) & 3;
                self.ch3.force_vol = v & 0x80 != 0;
            }
            0x74 => {
                self.ch3.freq = (self.ch3.freq & 0x700) | v as u16;
            }
            0x75 => {
                self.ch3.freq = (self.ch3.freq & 0xFF) | (((v & 7) as u16) << 8);
                self.ch3.length_en = v & 0x40 != 0;
                if v & 0x80 != 0 {
                    self.ch3.trigger();
                }
            }
            0x78 => {
                self.ch4.length_load = v & 0x3F;
                self.ch4.length = 64 - (v & 0x3F) as u16;
            }
            0x79 => {
                self.ch4.env_period = v & 7;
                self.ch4.env_add = v & 8 != 0;
                self.ch4.env_init = (v >> 4) & 0xF;
                self.ch4.dac_on = v & 0xF8 != 0;
                if !self.ch4.dac_on {
                    self.ch4.enabled = false;
                }
            }
            0x7C => {
                self.ch4.divisor = v & 7;
                self.ch4.width7 = v & 8 != 0;
                self.ch4.shift = (v >> 4) & 0xF;
            }
            0x7D => {
                self.ch4.length_en = v & 0x40 != 0;
                if v & 0x80 != 0 {
                    self.ch4.trigger();
                }
            }
            0x80 => {
                self.soundcnt_l = (self.soundcnt_l & 0xFF00) | v as u16;
            }
            0x81 => {
                self.soundcnt_l = (self.soundcnt_l & 0x00FF) | ((v as u16) << 8);
            }
            0x82 => {
                self.soundcnt_h = (self.soundcnt_h & 0xFF00) | v as u16;
            }
            0x83 => {
                self.soundcnt_h = (self.soundcnt_h & 0x00FF) | ((v as u16) << 8);
                if v & 0x08 != 0 {
                    self.fifo[0].clear();
                }
                if v & 0x80 != 0 {
                    self.fifo[1].clear();
                }
            }
            0x84 => {
                let en = v & 0x80 != 0;
                if !en && self.master_en {
                    self.reset_psg();
                }
                self.master_en = en;
            }
            0x88 => {
                self.soundbias = (self.soundbias & 0xFF00) | v as u16;
            }
            0x89 => {
                self.soundbias = (self.soundbias & 0x00FF) | ((v as u16) << 8);
                self.resolution = ((self.soundbias >> 14) & 3) as u32;
                self.hp_r = hp_coeff(self.rate());
            }
            0x90..=0x9F => {
                let bank = if self.ch3.bank == 0 { 1 } else { 0 };
                self.ch3.ram[bank * 16 + (addr as usize - 0x90)] = v;
            }
            _ => {}
        }
    }

    fn reset_psg(&mut self) {
        let ram = self.ch3.ram;
        self.ch1 = Square {
            has_sweep: true,
            ..Default::default()
        };
        self.ch2 = Square::default();
        self.ch3 = Wave::default();
        self.ch3.ram = ram;
        let nlead = self.ch4.lead;
        self.ch4 = Noise { lead: nlead, ..Default::default() };
        self.soundcnt_l = 0;
    }
}
