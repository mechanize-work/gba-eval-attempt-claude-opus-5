// Native test harness: run a ROM and dump frames / audio for comparison
// with the oracle. Not part of the wasm artifact.

use gba_emu::harness_api::*;
use std::io::Write;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() < 3 {
        eprintln!("usage: harness <rom> <frames> [--replay f] [--dump-frames dir] [--dump-audio f] [--frame-list 1,2,3]");
        std::process::exit(1);
    }
    if args[1] == "--selftest" {
        let frames: i32 = args.get(2).map(|s| s.parse().unwrap()).unwrap_or(8);
        println!("{}", gba_emu::emu_selftest(frames));
        return;
    }
    let rom_path = &args[1];
    let frames: u32 = args[2].parse().unwrap();
    let mut replay: Option<String> = None;
    let mut dump_frames: Option<String> = None;
    let mut dump_audio: Option<String> = None;
    let mut frame_list: Option<Vec<u32>> = None;
    let mut i = 3;
    while i < args.len() {
        match args[i].as_str() {
            "--replay" => {
                replay = Some(args[i + 1].clone());
                i += 2;
            }
            "--dump-frames" => {
                dump_frames = Some(args[i + 1].clone());
                i += 2;
            }
            "--dump-audio" => {
                dump_audio = Some(args[i + 1].clone());
                i += 2;
            }
            "--frame-list" => {
                frame_list = Some(
                    args[i + 1]
                        .split(',')
                        .map(|s| s.parse().unwrap())
                        .collect(),
                );
                i += 2;
            }
            _ => {
                i += 1;
            }
        }
    }

    let rom = std::fs::read(rom_path).expect("rom");
    let mut events: Vec<(u32, u32)> = Vec::new();
    if let Some(rp) = &replay {
        let txt = std::fs::read_to_string(rp).expect("replay");
        for line in txt.lines() {
            let line = line.trim();
            if line.is_empty() || line.starts_with('#') {
                continue;
            }
            let mut it = line.split_whitespace();
            let f: u32 = it.next().unwrap().parse().unwrap();
            let k = it.next().unwrap();
            // the replay format spells the key mask in hex, with or without 0x
            let k = u32::from_str_radix(k.trim_start_matches("0x"), 16).unwrap();
            events.push((f, k));
        }
    }

    init();
    if let Ok(p) = std::env::var("PRERUN") {
        state().prerun_frames = p.parse().unwrap();
    }
    if let Ok(t) = std::env::var("FIFOLEAD") {
        state().fifo_lead = t.parse().unwrap();
    }
    if let Ok(t) = std::env::var("FIFOTH") {
        state().fifo_threshold = t.parse().unwrap();
    }
    if let Ok(l) = std::env::var("PSGLEAD") {
        let v: i32 = l.parse().unwrap();
        state().apu.psg_lead = v;
    }
    if let Ok(o) = std::env::var("OUTDELAY") {
        let v: i64 = o.parse().unwrap();
        state().apu.out_delay_adj = v;
        state().apu.sample_counter -= v;
    }
    if let Ok(n) = std::env::var("NOISELEAD") {
        state().apu.ch4.lead = n.parse().unwrap();
    }
    if let Ok(q) = std::env::var("SEQADJ") {
        state().apu.seq_phase_adj = q.parse().unwrap();
        let adj = state().apu.seq_phase_adj;
        state().apu.seq_counter -= adj;
    }
    if let Ok(q) = std::env::var("PSGQ") {
        state().apu.psg_quantum = q.parse().unwrap();
    }
    if let Ok(w) = std::env::var("WATCH") {
        let a = u32::from_str_radix(w.trim_start_matches("0x"), 16).unwrap();
        state().watch_addr = a;
    }
    let buf = rom_buffer();
    buf[..rom.len()].copy_from_slice(&rom);
    load_rom(rom.len() as i32);

    if let Some(d) = &dump_frames {
        std::fs::create_dir_all(d).ok();
    }
    if std::env::var("IOHIST").is_ok() {
        state().io_read_hist = vec![0; 0x400];
    }
    if let Ok(a) = std::env::var("AUDDBG") {
        state().apu.dbg_aud = a.parse().unwrap();
    }
    if let Ok(d) = std::env::var("PPUDBG") {
        let mut it = d.split(',');
        state().ppu.dbg_on = true;
        state().ppu.dbg_row = it.next().unwrap().parse().unwrap();
        state().ppu.dbg_x = it.next().unwrap_or("0").parse().unwrap();
    }
    if let Ok(b) = std::env::var("OBJBUDLOG") {
        state().ppu.dbg_budget = b.parse().unwrap();
    }

    if let Ok(v) = std::env::var("IOLOG") {
        let mut it = v.split(',');
        state().iolog = (it.next().unwrap().parse().unwrap(), it.next().unwrap().parse().unwrap());
    }

    let prof_range: Option<(u32, u32)> = std::env::var("PCPROF").ok().map(|v| {
        let mut it = v.split(',');
        (it.next().unwrap().parse().unwrap(), it.next().unwrap_or("0").parse().unwrap())
    });

    let mut audio: Vec<i16> = Vec::new();
    let mut ev = 0;
    for f in 0..frames {
        if let Some((a, b)) = prof_range {
            let g = state();
            g.prof_on = f >= a && f <= b;
            g.prof_last = g.cycles;
        }
        while ev < events.len() && events[ev].0 == f {
            set_keys(events[ev].1);
            ev += 1;
        }
        run_frame();
        if let Ok(r) = std::env::var("REGDUMP") {
            if r.split(',').any(|x| x.parse::<u32>() == Ok(f)) {
                let p = &state().ppu;
                eprintln!(
                    "f{} dispcnt={:04X} bgcnt={:04X?} hofs={:?} vofs={:?} mosaic={:04X} bldcnt={:04X} bldalpha={:04X} bldy={:04X} winin={:04X} winout={:04X}",
                    f, p.dispcnt, p.bgcnt, p.bghofs, p.bgvofs, p.mosaic, p.bldcnt, p.bldalpha, p.bldy, p.winin, p.winout
                );
            }
        }
        if std::env::var("CYCLOG").is_ok() {
            eprintln!("frame {} end cyc={}", f, state().cycles);
        }
        let n = audio_samples();
        if std::env::var("AUDN").is_ok() && f < 6 { eprintln!("frame {} samples {}", f, n); }
        let ab = audio_buffer();
        audio.extend_from_slice(&ab[..(n as usize) * 2]);
        let want = match &frame_list {
            Some(l) => l.contains(&f),
            None => true,
        };
        if want {
            if let Some(d) = &dump_frames {
                let fb = framebuffer();
                let mut out = Vec::with_capacity(240 * 160 * 3 + 32);
                out.extend_from_slice(b"P6\n240 160\n255\n");
                for p in fb.iter() {
                    out.push((*p & 0xFF) as u8);
                    out.push(((*p >> 8) & 0xFF) as u8);
                    out.push(((*p >> 16) & 0xFF) as u8);
                }
                let path = format!("{}/frame_{:05}.ppm", d, f);
                std::fs::write(path, out).unwrap();
            }
        }
    }

    if std::env::var("PCEND").is_ok() {
        let g = state();
        eprintln!("pc={:08X} cpsr={:08X} r12={} r11={:08X}", g.cpu.r[15], g.cpu.cpsr, g.cpu.r[12], g.cpu.r[11]);
    }
    if std::env::var("OAMDUMP").is_ok() {
        let g = state();
        for i in 0..128 {
            let a0 = (g.ppu.oam[i * 8] as u16) | ((g.ppu.oam[i * 8 + 1] as u16) << 8);
            let a1 = (g.ppu.oam[i * 8 + 2] as u16) | ((g.ppu.oam[i * 8 + 3] as u16) << 8);
            let a2 = (g.ppu.oam[i * 8 + 4] as u16) | ((g.ppu.oam[i * 8 + 5] as u16) << 8);
            eprintln!("obj {:3}: {:04X} {:04X} {:04X}", i, a0, a1, a2);
        }
        for i in 0..32 {
            let g = |o: usize| (g.ppu.oam[i * 32 + o] as u16) | ((g.ppu.oam[i * 32 + o + 1] as u16) << 8);
            eprintln!("aff {:2}: pa={:04X} pb={:04X} pc={:04X} pd={:04X}", i, g(6), g(14), g(22), g(30));
        }
    }
    if std::env::var("PRAMDUMP").is_ok() {
        let g = state();
        let mut out = String::new();
        for i in 0..512 {
            let v = (g.ppu.pram[i * 2] as u16) | ((g.ppu.pram[i * 2 + 1] as u16) << 8);
            out.push_str(&format!("{:04X} ", v & 0x7FFF));
        }
        eprintln!("pram: {}", out);
    }
    if let Ok(a) = std::env::var("VRAMDUMP") {
        let g = state();
        let base = usize::from_str_radix(a.trim_start_matches("0x"), 16).unwrap();
        let mut out = String::new();
        for i in 0..32 {
            out.push_str(&format!("{:02X} ", g.ppu.vram[base + i]));
        }
        eprintln!("vram[{:X}]: {}", base, out);
    }
    if std::env::var("IOHIST").is_ok() {
        let mut v: Vec<(u32, usize)> = state()
            .io_read_hist
            .iter()
            .enumerate()
            .map(|(i, c)| (*c, i))
            .filter(|(c, _)| *c > 0)
            .collect();
        v.sort();
        v.reverse();
        for (c, i) in v.iter().take(20) {
            eprintln!("io read {:03X}: {}", i, c);
        }
    }
    if prof_range.is_some() {
        let mut v: Vec<(u32, u64)> = state().prof.iter().map(|(k, c)| (*k, *c)).collect();
        v.sort_by_key(|e| std::cmp::Reverse(e.1));
        let tot: u64 = v.iter().map(|e| e.1).sum();
        eprintln!("total {} cycles", tot);
        for (pc, c) in v.iter().take(24) {
            eprintln!("  {:08X} {:8} ({:4.1}%)", pc, c, 100.0 * *c as f64 / tot as f64);
        }
    }
    if std::env::var("SWIHIST").is_ok() {
        for (i, c) in state().swi_hist.iter().enumerate() {
            if *c > 0 {
                eprintln!("swi {:02X}: {}", i, c);
            }
        }
    }
    if std::env::var("WATCH").is_ok() {
        let px = state().watch_px.clone();
        for (i, (c, pcvc, v)) in state().watch_log.iter().enumerate() {
            eprintln!("cyc={} vcount={} ppucyc={} pc={:06X} val={:04X}", c, pcvc >> 24, px[i], pcvc & 0xFF_FFFF, v);
        }
    }

    if let Some(a) = &dump_audio {
        let rate = audio_rate() as u32;
        let mut f = std::fs::File::create(a).unwrap();
        let data_len = (audio.len() * 2) as u32;
        f.write_all(b"RIFF").unwrap();
        f.write_all(&(36 + data_len).to_le_bytes()).unwrap();
        f.write_all(b"WAVEfmt ").unwrap();
        f.write_all(&16u32.to_le_bytes()).unwrap();
        f.write_all(&1u16.to_le_bytes()).unwrap();
        f.write_all(&2u16.to_le_bytes()).unwrap();
        f.write_all(&rate.to_le_bytes()).unwrap();
        f.write_all(&(rate * 4).to_le_bytes()).unwrap();
        f.write_all(&4u16.to_le_bytes()).unwrap();
        f.write_all(&16u16.to_le_bytes()).unwrap();
        f.write_all(b"data").unwrap();
        f.write_all(&data_len.to_le_bytes()).unwrap();
        for s in &audio {
            f.write_all(&s.to_le_bytes()).unwrap();
        }
    }
    println!("{{\"frames\": {}, \"audio_samples\": {}}}", frames, audio.len() / 2);
}
