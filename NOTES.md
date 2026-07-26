# Emulator accuracy notes

Findings from black-box probing of the reference emulator (`oracle`, mesen). Each
item was measured with a purpose-built probe ROM under `probe/`; the helper
scripts live in `.work/`.

## CPU

* `MSR` with an immediate operand is encoded with bit 25 set, so the PSR-transfer
  test must mask bit 25 out: `(op & 0x0D90_0000) == 0x0100_0000`. Testing
  `0x0F90_0000` silently turned every `msr cpsr_f, #imm` into a no-op.
* `LDRSH` from an odd address behaves as `LDRSB` at that address, i.e. it sign
  extends the *high* byte of the aligned halfword.
* `MUL`/`MLA` leave a "meaningless" carry: for the 32-bit forms it is
  `(Rs >> 30) == 0b10`. The 64-bit forms depend on both operands through the
  Booth multiplier's early termination and are not modelled (the conformance ROM
  masks C out of the multiply section).
* BIOS-region reads from outside the BIOS return the opcode the BIOS prefetched,
  i.e. the word at `last_bios_pc + 8`. The provided stub's boot tail differs from
  a real BIOS, so the post-boot value is forced to `0xE129F000`.
* Unmapped reads return the CPU's prefetched opcode (`[$+8]` in ARM state,
  `[$+4]` duplicated in THUMB) unless a DMA is running, in which case the DMA's
  latched value is returned.
* Instruction and DMA cycle counts all match (`probe/gentiming.py`, 170+
  measurements). A DMA costs four idle cycles before its first transfer, not
  the two GBATEK describes; the probe renders two measurements to a scanline
  now that there are more of them than there are lines, and needs 320 frames
  to finish drawing them all. One known deviation: a read of a volatile IO register that
  directly follows a data access samples 2 cycles earlier than the reference,
  because the pipeline's next-instruction fetch is not reordered ahead of the
  current instruction's data cycle.

## APU

* The frame sequencer is the usual 512 Hz one (32768 cycles per step, phase 0 at
  power-on) with length counters on steps 0/2/4/6 and the sweep on 2/6, but the
  envelope steps on step 3 rather than the Game Boy's step 7.
* Square and noise channels latch their output level when the waveform bit
  toggles, so an envelope step part-way through a phase is inaudible until the
  next edge. Still open: the step that takes the envelope to zero shows up ~30
  samples after the sequencer tick in the reference, which is neither the next
  duty step nor the next edge (leaves ~4% of samples differing on a long decay).
* A sound FIFO is not primed when its DMA is enabled, so DirectSound audio
  starts two timer periods after the timer is enabled.
* The reference's output lags the machine it is emulating: its sample for a
  given moment reflects the state about 870 cycles later. `probe/genfifo.py`
  shows this directly -- it makes a sound DMA raise an interrupt on every
  refill and timestamps those with a free-running timer, and the refills line
  up within a dozen cycles when the FIFO pops exactly on the timer overflow
  (no lead) and the refill is requested at 14 bytes or fewer. So the sample
  grid carries the delay (`OUTPUT_DELAY`), the initial ring cut drops two pairs
  to keep the stream aligned, and each channel only needs a small residual:
  -270 for a square (plus half a duty step, `p / 64`), -22 for the wave, 630
  for the noise (plus `p / 4`).
* A trigger's head start is more than one step when the period is short, so the
  duty position -- and, for the noise channel, the LFSR -- advances with it
  rather than the offset wrapping.
* FIFO pops run on their own copy of the timer counter, `FIFO_LEAD` = 871 cycles
  ahead of the interrupt-visible one. This makes every sample rate probed
  (periods 512..32768, including odd ones) sample-exact.
* The FIFO refill DMA is requested when 12 or fewer bytes are queued; the
  documented "half empty" (16) leaves one byte too many when a game restarts a
  sound DMA mid-stream.
* `WAVE_LEAD` and `NOISE_LEAD` are the same idea for the other channels, but
  plain calibrated offsets; noise with shift >= 7 still starts a few samples off.
* The pops run four cycles ahead of the timer overflow (`FIFO_LEAD`): that is
  what suits trogdor and xniq, which both drive two FIFOs off one timer, and
  every DirectSound probe period tried except 916, which is still one output
  sample early.
* `probe/genrace.py` (with `.work/racetest.sh`) plays DirectSound from the very
  first cycles after power-on -- in `static` mode a 16-byte ramp with the DMA
  source fixed, otherwise a counter the CPU rewrites in a spin loop, which also
  times the DMA's reads against the CPU's writes. It is the only probe that
  sees the *start* of the reference's stream, and it showed two things the
  earlier ones could not:
  - the reference's 2048-pair ring does not throw old samples away when it
    fills. It keeps the start of the stream and lets the newest sample replace
    the last entry, so the host's first read is the beginning of the stream
    with the sample of the moment at its end.
  - that first read starts two samples earlier than this emulator's did
    (`AUDIO_START_LEAD`); the sampling phase is unchanged, so every other probe
    is unaffected.
  With both, the probe is sample-exact at periods 256 and 1024, and matches for
  the first 2048 samples at 512 (where a pop and an output sample fall on the
  same 512-cycle grid and the reference emits one more sample at the ring
  boundary than this does).
* Still open: anguna's music is 95% of samples exact, and 56% once the recorded
  input takes it into gameplay, where the two streams share no lag at all --
  the game is mixing different data, though its video is pixel-exact for the
  same 400 frames and it never reads a sound or timer register. The likely
  cause is the game's buffer writes racing the sound DMA's reads of the same
  memory.

## PPU

* Horizontal BG mosaic latches the raw pixel value, but the palette bank comes
  from the map entry the fetcher has *currently* reached, not from the latched
  block. This is only observable in 4bpp (8bpp has no per-tile bank).
* Forced blank whites out the whole scanline it appears on, whether it was set
  or cleared part-way through the line.

### Objects

Probed with `probe/genobj2.py` (fully specified objects over patterned object
VRAM, so every texel is opaque and its colour identifies the byte it came from)
and shrunk to minimal object sets with `tools/objddmin.py`.

* Priority: an object that covers a pixel keeps that pixel even when the texel
  it samples is transparent or unreadable, i.e. a later object with a worse
  priority cannot replace what is underneath. A pixel another object has
  already won is not fetched at all.
* Character mapping: with 2D mapping the tiles are a 32-tile-wide grid and a
  sprite's columns wrap back to the left of that grid; with 1D mapping the
  tiles are a plain run. The address wraps into the 32K of object VRAM.
* In a bitmap mode the first 16K of object VRAM belongs to the frame buffer:
  the test is `address < 0x4000` on the address the object asks for *before*
  it wraps, so a tile that straddles the boundary is half drawn.
* Shape 3 (prohibited) is drawn as an 8x8 object whatever the size field says.
* Vertical placement is signed rather than wrapped: an object whose box would
  run past line 255 (`y + box_height >= 256`) is placed at `y - 256`, so only
  the part that comes round the top is drawn and the lines from `y` down to 255
  show nothing. A double-size object at y=128 is therefore invisible, and one
  whose box wraps costs 2 cycles on the lines below `y` rather than its full
  walk. `.work/affrot.sh` shows this with a rotated sprite, whose corners reach
  outside the middle band and so make the difference visible.
* Mosaic: the source position sampled at the start of each screen-aligned block
  is held for the rest of the block, but only what an actual fetch found is
  held -- a block whose first pixel is hidden behind another object holds
  nothing and the pixels after it fetch for themselves, while a block that
  starts on a transparent texel is transparent throughout. For a rotated
  object, whether a pixel is drawn is decided by its own position, and mosaic
  only changes where it reads from.
* A semi-transparent object blends with the layer below even where the window
  in force has colour effects disabled.
* Object mosaic is modelled as a post-pass over the finished object line
  (`obj_mosaic_line`) rather than as a hold carried along each object's walk.
  Every pixel records the object whose fetch owns it (`owner`, transparent
  fetches included -- but a transparent fetch only takes a pixel nobody owns
  yet), what that fetch found (`fcolor`/`fsemi`), and who drew the colour on
  show (`downer`); the pass then replays, over each pixel a mosaicked object
  owns, the block's first pixel that same object still owns. That is what makes
  the two measured rules hold at once: when another object covers the start of
  a mosaic block the hold comes from the first pixel of the block the mosaicked
  object *keeps* (the reference behaves as if the covering object had been
  drawn first, even though it is later in OAM), and a block whose own first
  fetch is transparent stays transparent.
* The two-object case `.work/objkeepf.sh objmos 77,90` is what is left: a
  mosaicked rotated object covered by a higher-priority one. Where the covering
  object's own transform lands outside its sprite, the reference still shows
  the mosaicked object -- at a source position its own per-pixel transform
  would have put outside the sprite. So the reference really is holding the
  *source position* across the block, not just the colour. Latching the source
  at the first pixel of each block (`hold` in the object walk) was measured and
  is worse overall -- `pp_objmos` 437, `pp_all` 138 -- because the latch then
  comes from a pixel the covering object hides, and a two-pass render (latch at
  the first pixel whose colour survives) cannot work either: in this very case
  no pixel of the block survives the first pass.
* Five models have now been measured against `pp_objmos`/`pp_all`: the post-pass
  (441/28, kept), a per-object hold latched at the first unblocked pixel
  (437/138), holding the *source position* across the block for rotated objects
  only (612/156), and filling the pixels a rotated object samples outside
  itself from the block's source either always or only in gaps inside its own
  run (517/41 both). None of them beat the post-pass on both probes.
* Still not exact: 441 differing pixels a frame in `pp_objmos` against 375 for
  the older per-object hold, but 28 in `pp_all` against 90, so the post-pass is
  the better of the two and the one kept. What it still misses is a rotated
  mosaicked object whose transform lands outside the sprite in the middle of a
  block: the reference fills those pixels from the block's source and this does
  not. Extending ownership to outside-sampling pixels (`fout`) was measured and
  is wrong -- `pp_objmos` 517, `pp_all` 41 -- because a block that samples
  outside at its *start* really does draw nothing.

### Per-scanline OBJ cycle budget

1232 cycles (960 with H-Blank Interval Free), not the 1210/954 in GBATEK.

* normal object: `2 * ceil(n / 2)` cycles, rotated: `10 + 2 * n`
* `n` counts the pixels from the left screen edge, so a left overhang is
  clipped (`x + width - 512` for `x > 256`) while a right overhang is not
* an object placed past the right edge (`240 <= x <= 256`) still costs
  `x + width - 256`
* any object that is disabled, off this line or fully off screen still costs 2
* the object the budget runs out on is *not* dropped: it draws the pixels the
  engine reached, which is the budget left when it started minus a fixed setup
  (6 cycles for a normal object, 16 for a rotated one, which then draws one
  pixel per two cycles). `.work/budcut.sh` measures this directly.

## VRAM contention

The PPU reads VRAM while it draws and a CPU access that lands on a cycle it is
reading in is held until it lets go. `probe/genvram.py` times one access at a
chosen point in a scanline; every variant it generates is padded to the same
code size, so the copy into IWRAM and the scanline sync before it take the same
time whatever is being timed and the access lands where it is meant to.
`.work/vrslots.sh` walks the access one cycle at a time, `.work/vrline.sh`
spreads 32 of them over a whole line, and `.work/vrchk.sh` checks a whole sweep
against the reference. Positions below are `ppu_cyc` at the access.

* bitmap modes: one halfword every four cycles -- 36, 40, ... 1004 (243 reads).
* text backgrounds: two halfwords of character data and one map entry per
  8-pixel tile, at 33, 37 and 53 for BG0, one cycle later for each background
  index, and 32 cycles later for each following tile, for 31 tiles (one past
  the right edge). A 256-colour background reads four halfwords of character
  data, so it adds 45 and 61.
* affine backgrounds: a map byte and a character byte for every pixel, so two
  cycles out of every four -- 35, 36, 39, 40 ... for BG2, two cycles later for
  BG3, 243 pixels. Two affine backgrounds together hold the bus for the whole
  of H-Draw, and an access at the start of it waits ~970 cycles.
* object character data (from 0x06010000 in text modes, 0x06014000 in bitmap
  ones) is a bank of its own and the background fetches never conflict with it.
* the hold is the rest of the run of busy cycles the access lands in, and a
  32-bit access takes two bus cycles, so it can be held twice.

Not modelled: the reference charges nothing at all for a run of exactly two or
three VRAM accesses from separate instructions (`strh; strh`), while a single
access, runs of four or more, and LDM/STM bursts are all charged exactly as
this models them. Since the first access of a run of three and of a run of four
are identical up to that point, whatever the reference is doing there is not a
per-access rule. That is what the remaining slope differences in
`probe/gentiming.py` are (~0.03 cycles an instruction).
The object engine's own fetches are not modelled either.

## Mid-scanline register writes

`probe/rasterw.s` writes BG0HOFS a few pixels into line 50 and
`probe/genraster.py` sweeps the delay. The reference renders as the beam
advances, in 8-pixel blocks: a write that lands inside a line takes effect from
the start of the next block. This emulator now does the same -- `ppu_catch_up()`
draws the part of the line the beam has passed before any write the PPU reads
(IO register, palette, VRAM or OAM) is applied, and the rest is drawn at
H-Blank. `PIXEL_OFFSET` (12 cycles) places the first block boundary; it was fitted by
sweeping the delay until the column a mid-line BG0HOFS write first shows at
matches.

A background's *vertical* scroll lags its horizontal one by one block: the same
mid-line write shows 8 pixels later. `probe/genrasterv.py` (256-colour, tile
data that varies down the tile) with `.work/vofs2.sh`, and
`probe/genraster4.py` (16-colour, every tile row a solid colour of its own)
with `.work/vofs4.sh`, both show it. The renderer keeps `bgvofs_l`, the value a
block is drawn with, and moves it up to the register at every block boundary;
it is refreshed outright when a line ends. Lags of two blocks, none at all, and
a whole-line latch are all measurably worse.

The residual on both probes (a line here and there out of six frames) is the
couple of cycles of jitter in polled IO reads, not the renderer.

The frame the host sees ends 1024 cycles before V-Blank (`FRAME_BOUNDARY_LEAD`,
fixed by where the reference cuts its 2048-pair audio ring), which is inside
line 159, so that line is finished early when the frame is handed over.

## Input

The replay format the oracle takes is `<frame> <keys_hex>`, and it silently
ignores a line whose key mask is written with an `0x` prefix -- the harness
accepts both, so a replay meant for both emulators must leave the prefix off.

`probe/genkeys.py` records KEYINPUT once per frame at a chosen scanline (with an
optional delay into it). The reference latches the host's keys as V-Blank
starts, i.e. the keys set for frame N first become visible to the game 1024
cycles after the frame the host sees ends. With that, anguna is pixel-exact for
400 frames of recorded input (`.work/replay.sh dev-roms/anguna.gba 400`).

## Current status (probe suite)

* CPU conformance (`probe/gencpu.py`) exact; cycle timing (`probe/gentiming.py`)
  has no offset differences left and 4 slope differences, all of them runs of
  back-to-back VRAM stores (see the contention notes above).
* All BG/window/blend PPU sweeps and the `objonly`, `objsafe`, `objsafe2`,
  `objblend`, `objwin`, `obj1d_s0m0` and `obj2d_s0m0` object sweeps: exact.
  `objmos` 441 and `all` 28 differing pixels per frame remain (128 randomly
  configured objects per frame, so a few rules are still missing; use
  `tools/objddmin.py <feature>` to shrink a failure to a minimal object set).
* Object fetches conflict with the CPU too (`.work/vrslots.sh 0 0x9000
  strh_oam 60 -2 14 5 0 8`): with eight 64x64 objects on the line, OAM writes
  are held at cycles 194, 196 and 198 and object VRAM writes every two cycles
  from 198. Not modelled -- games write OAM in V-Blank.
* xniq under the recorded input differs on six pixels of one line (line 40,
  x=61..66) for 171 frames out of 600 -- one background row of a box border.
  The game writes BG0VOFS from an H-Blank handler that runs 99 cycles into the
  *next* line, and the reference draws that line as if the write had not
  happened at all, which no lag short of a whole-line latch reproduces. A
  whole-line latch fixes those six pixels and costs far more on the scroll
  probes, so it is not modelled.
* dev-roms video: anguna, another-world, trogdor, xniq exact for 900 frames;
  meteorain differs on 3 transient frames out of 900. The game's main loop
  reaches a backdrop write about 50 scanlines later than the reference does,
  which is roughly what the unmodelled fractional VRAM-store contention during
  H-Draw would account for.
* dev-roms audio: another-world, trogdor, meteorain, xniq sample-exact for 300
  frames; anguna 95%, and 56% once the recorded input takes it into gameplay
  (see the FIFO notes above -- the video is exact there).
* Every audio probe (PSG duty/volume/panning/sweep at slow and fast periods,
  wave, noise, DirectSound at seven sample rates, envelopes, length counters) is
  sample-exact.
