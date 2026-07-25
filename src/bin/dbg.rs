use gba_emu::harness_api::*;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let rom = std::fs::read(&args[1]).expect("rom");
    let steps: u64 = args[2].parse().unwrap();
    let trace_from: u64 = if args.len() > 3 {
        args[3].parse().unwrap()
    } else {
        u64::MAX
    };
    init();
    if std::env::var("NOPRERUN").is_ok() {
        state().prerun_frames = 0;
    }
    if let Ok(w) = std::env::var("WATCHADDR") {
        state().watch_addr = u32::from_str_radix(w.trim_start_matches("0x"), 16).unwrap();
    }
    let buf = rom_buffer();
    buf[..rom.len()].copy_from_slice(&rom);
    load_rom(rom.len() as i32);
    let g = state();
    if let Ok(path) = std::env::var("TRACE") {
        use std::io::Write;
        let f = std::fs::File::create(path).unwrap();
        let mut w = std::io::BufWriter::new(f);
        for _ in 0..steps {
            let _ = writeln!(w, "{:08X} {:08X} {:08X}", g.cpu.r[15], g.cpu.cpsr, g.cpu.r[0]);
            g.step();
        }
        return;
    }
    if std::env::var("PROFILE").is_ok() {
        if let Ok(sk) = std::env::var("SKIPF") {
            for _ in 0..sk.parse::<u64>().unwrap() {
                run_frame();
            }
        }
        let mut map = std::collections::HashMap::<u32, u64>::new();
        let mut order: Vec<u32> = Vec::new();
        for _ in 0..steps {
            let pc = g.cpu.r[15];
            let e = map.entry(pc).or_insert(0);
            if *e == 0 {
                order.push(pc);
            }
            *e += 1;
            g.step();
        }
        let mut v: Vec<_> = map.iter().map(|(k, c)| (*c, *k)).collect();
        v.sort();
        v.reverse();
        println!("unique pcs: {}", v.len());
        if let Ok(list) = std::env::var("PCS") {
            for p in list.split(',') {
                let pc = u32::from_str_radix(p.trim_start_matches("0x"), 16).unwrap();
                println!("  PC {:08X} -> {}", pc, map.get(&pc).copied().unwrap_or(0));
            }
        }
        println!("first pcs: {:?}", &order[..order.len().min(0)]);
        for (c, pc) in v.iter().take(40) {
            println!("  {:08X}  {}", pc, c);
        }
        println!(
            "final pc={:08X} cpsr={:08X} dispcnt={:04X} vcount={} cyc={} ie={:04X} if={:04X} ime={}",
            g.cpu.r[15], g.cpu.cpsr, g.ppu.dispcnt, g.ppu.vcount, g.cycles, g.ie, g.iff, g.ime
        );
        return;
    }
    if let Ok(n) = std::env::var("PPUDBG") {
        let n: u64 = n.parse().unwrap();
        for _ in 0..n {
            run_frame();
        }
        g.ppu.dbg_row = std::env::var("DBGROW").ok().and_then(|v| v.parse().ok()).unwrap_or(0);
        g.ppu.dbg_x = std::env::var("DBGX").ok().and_then(|v| v.parse().ok()).unwrap_or(144);
        g.ppu.dbg = true;
        run_frame();
        g.ppu.dbg = false;
        return;
    }
    if let Ok(d) = std::env::var("DUMP") {
        let mut it = d.split(',');
        let addr = u32::from_str_radix(it.next().unwrap().trim_start_matches("0x"), 16).unwrap();
        let len: u32 = it.next().unwrap_or("256").parse().unwrap();
        for _ in 0..steps {
            run_frame();
        }
        let mut out = Vec::new();
        for i in 0..len {
            out.push(g.load8(addr + i));
        }
        std::fs::write("/tmp/dump.bin", &out).unwrap();
        println!("dumped {} bytes from {:08X}", len, addr);
        return;
    }
    if std::env::var("REGS").is_ok() {
        for _ in 0..steps {
            run_frame();
        }
        if g.watch_addr != 0 {
            let n = g.watch_log.len();
            println!("watch writes: {}", n);
            for (c, pc, v) in g.watch_log.iter().skip(n.saturating_sub(30)) {
                println!("  cyc={} (f{:.3}) line={} pc={:06X} val={:04X}", c, *c as f64 / 280896.0, pc >> 24, pc & 0xFFFFFF, v);
            }
        }
        println!("WAITCNT={:04X} IE={:04X} IF={:04X} IME={} cyc={}", g.waitcnt, g.ie, g.iff, g.ime, g.cycles);
        println!("APU master={} SOUNDCNT_L={:04X} SOUNDCNT_H={:04X} BIAS={:04X} fifoA={} fifoB={} curA={} curB={}", g.apu.master_en, g.apu.soundcnt_l, g.apu.soundcnt_h, g.apu.soundbias, g.apu.fifo[0].count, g.apu.fifo[1].count, g.apu.fifo[0].cur, g.apu.fifo[1].cur);
        println!("APU pops={} nonzero={} nonzero_out={} buflen={}", g.apu.dbg_pops, g.apu.dbg_nonzero, g.apu.dbg_nonzero_out, g.apu.buffer.len());
        for i in 0..4 { let t=&g.timers[i]; println!("TM{} cnt={:04X} reload={:04X} ctrl={:04X}", i, t.counter, t.reload, t.control); }
        for i in 0..4 { let d=&g.dma[i]; println!("DMA{} sad={:08X} dad={:08X} cnt={:04X} ctrl={:04X}", i, d.sad, d.dad, d.cnt, d.ctrl); }
        let p = &g.ppu;
        println!("DISPCNT={:04X} DISPSTAT={:04X}", p.dispcnt, p.dispstat);
        for i in 0..4 {
            println!(
                "BG{}CNT={:04X} hofs={:04X} vofs={:04X}",
                i, p.bgcnt[i], p.bghofs[i], p.bgvofs[i]
            );
        }
        println!(
            "WININ={:04X} WINOUT={:04X} WIN0H={:04X} WIN1H={:04X} WIN0V={:04X} WIN1V={:04X}",
            p.winin, p.winout, p.win_h[0], p.win_h[1], p.win_v[0], p.win_v[1]
        );
        println!(
            "BLDCNT={:04X} BLDALPHA={:04X} BLDY={:04X} MOSAIC={:04X}",
            p.bldcnt, p.bldalpha, p.bldy, p.mosaic
        );
        print!("PAL:");
        for i in 0..16 {
            print!(" {:04X}", p.pram16(i * 2));
        }
        println!();
        return;
    }
    if std::env::var("DISPCNT").is_ok() {
        let mut prev = g.ppu.dispcnt;
        let mut n = 0;
        for i in 0..steps {
            if g.ppu.dispcnt != prev {
                println!(
                    "{:9} cyc={:8} (f{:6.3}) dispcnt {:04X} -> {:04X} pc={:08X}",
                    i,
                    g.cycles,
                    g.cycles as f64 / 280896.0,
                    prev,
                    g.ppu.dispcnt,
                    g.cpu.r[15]
                );
                prev = g.ppu.dispcnt;
                n += 1;
                if n > 40 {
                    return;
                }
            }
            g.step();
        }
        return;
    }
    if std::env::var("WATCH").is_ok() {
        for i in 0..steps {
            if g.ppu.dispcnt & 0x80 == 0 {
                println!(
                    "forced blank cleared at step {} cycle {} (frame {:.3}) dispcnt={:04X}",
                    i,
                    g.cycles,
                    g.cycles as f64 / 280896.0,
                    g.ppu.dispcnt
                );
                return;
            }
            g.step();
        }
        println!("never cleared");
        return;
    }
    if std::env::var("MODES").is_ok() {
        let mut prev = g.cpu.cpsr & 0x1F;
        let mut prev_pc = 0u32;
        let mut n = 0;
        for i in 0..steps {
            let m = g.cpu.cpsr & 0x1F;
            if m != prev {
                println!(
                    "{:9} mode {:02X} -> {:02X}  pc={:08X} (from {:08X}) lr={:08X}",
                    i, prev, m, g.cpu.r[15], prev_pc, g.cpu.r[14]
                );
                prev = m;
                n += 1;
                if n > 60 {
                    return;
                }
            }
            prev_pc = g.cpu.r[15];
            g.step();
        }
        return;
    }
    if let Ok(bp) = std::env::var("BP") {
        let bp = u32::from_str_radix(bp.trim_start_matches("0x"), 16).unwrap();
        let nth: u32 = std::env::var("BPN").ok().and_then(|s| s.parse().ok()).unwrap_or(1);
        let back: usize = std::env::var("BACK")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(60);
        let mut ring: std::collections::VecDeque<String> = std::collections::VecDeque::new();
        let mut hits = 0;
        for _ in 0..steps {
            let pc = g.cpu.r[15];
            if ring.len() >= back {
                ring.pop_front();
            }
            let t = g.cpu.cpsr & 0x20 != 0;
            let mut s = format!(
                "pc={:08X} {} cpsr={:08X} ",
                pc,
                if t { "T" } else { "A" },
                g.cpu.cpsr
            );
            for r in 0..15 {
                s.push_str(&format!("r{}={:08X} ", r, g.cpu.r[r]));
            }
            ring.push_back(s);
            if let Ok(m) = std::env::var("BPMODE") {
                let m = u32::from_str_radix(m.trim_start_matches("0x"), 16).unwrap();
                if g.cpu.cpsr & 0x1F == m {
                    for l in &ring {
                        println!("{}", l);
                    }
                    return;
                }
            }
            let hit = match std::env::var("BPMASK") {
                Ok(m) => {
                    let m = u32::from_str_radix(m.trim_start_matches("0x"), 16).unwrap();
                    (pc & m) == bp
                }
                Err(_) => pc == bp,
            };
            if hit {
                hits += 1;
                if hits >= nth {
                    for l in &ring {
                        println!("{}", l);
                    }
                    let fwd: usize = std::env::var("FWD")
                        .ok()
                        .and_then(|s| s.parse().ok())
                        .unwrap_or(0);
                    for _ in 0..fwd {
                        g.step();
                        let pc = g.cpu.r[15];
                        let t = g.cpu.cpsr & 0x20 != 0;
                        print!(
                            "pc={:08X} {} cpsr={:08X} ",
                            pc,
                            if t { "T" } else { "A" },
                            g.cpu.cpsr
                        );
                        for r in 0..15 {
                            print!("r{}={:08X} ", r, g.cpu.r[r]);
                        }
                        println!();
                    }
                    return;
                }
            }
            g.step();
        }
        println!("bp not hit ({} hits)", hits);
        return;
    }
    for i in 0..steps {
        if i >= trace_from {
            let pc = g.cpu.r[15];
            let t = g.cpu.cpsr & 0x20 != 0;
            print!(
                "{:8} pc={:08X} {} cpsr={:08X} ",
                i,
                pc,
                if t { "T" } else { "A" },
                g.cpu.cpsr
            );
            for r in 0..15 {
                print!("r{}={:08X} ", r, g.cpu.r[r]);
            }
            println!("cyc={}", g.cycles);
        }
        g.step();
    }
    println!(
        "final pc={:08X} cpsr={:08X} dispcnt={:04X} vcount={} cyc={}",
        g.cpu.r[15], g.cpu.cpsr, g.ppu.dispcnt, g.ppu.vcount, g.cycles
    );
}
