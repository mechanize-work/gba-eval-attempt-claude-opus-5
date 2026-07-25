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
* Instruction and DMA cycle counts all match (`probe/gentiming.py`, 100+
  measurements). One known deviation: a read of a volatile IO register that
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
* FIFO pops run on their own copy of the timer counter, `FIFO_LEAD` = 871 cycles
  ahead of the interrupt-visible one. This makes every sample rate probed
  (periods 512..32768, including odd ones) sample-exact.
* The FIFO refill DMA is requested when 12 or fewer bytes are queued; the
  documented "half empty" (16) leaves one byte too many when a game restarts a
  sound DMA mid-stream.
* A square channel's trigger takes effect as if it had happened
  `period / 32 + PSG_LEAD` cycles earlier, which matches the reference for both
  the 128 Hz and the 8 Hz probes; the remaining lead constants
  (`WAVE_LEAD`, `NOISE_LEAD`) are plain calibrated offsets and only match — very short square periods and noise
  shift >= 7 start a few samples off. The frequency sweep's step timing is off by
  one sample at one step of a sweep-down.
* Still open: a rare phase coincidence (once per lcm(period, 512) cycles) puts a
  FIFO pop in the wrong output sample for some periods, and the FIFO occupancy at
  a DMA restart is still one byte off for some periods (anguna: one 0.25 s
  window differs).

## PPU

* Horizontal BG mosaic latches the raw pixel value, but the palette bank comes
  from the map entry the fetcher has *currently* reached, not from the latched
  block. This is only observable in 4bpp (8bpp has no per-tile bank).
* OBJ mosaic snaps the screen coordinate and holds the sprite's first pixel/line
  until the first block boundary inside the sprite.
* Per-scanline OBJ cycle budget: 1232 cycles (960 with H-Blank Interval Free),
  not the 1210/954 in GBATEK.
  - normal object: `2 * ceil(n / 2)` cycles, rotated: `10 + 2 * n`
  - `n` counts the pixels from the left screen edge, so a left overhang is
    clipped (`x + width - 512` for `x > 256`) while a right overhang is not
  - an object placed past the right edge (`240 <= x <= 256`) still costs
    `x + width - 256`
  - a prohibited shape (3) draws nothing but costs 8 cycles
  - any object that is disabled, off this line or fully off screen still costs 2
* Remaining gap: with 128 randomly-configured objects the reference has ~124
  more cycles left on some lines than this model predicts; every isolated cost
  measured so far matches, so something about the combination is still missing.
  Real games (`dev-roms/*`) are unaffected.

## Mid-scanline register writes

`probe/rasterw.s` writes BG0HOFS a few pixels into line 50. The reference applies
the new scroll from that pixel onwards (pixels 0..7 keep the old value, 8..239
use the new one), i.e. it renders backgrounds as the beam advances rather than a
whole line at a time. This emulator renders each line once at its end, so any
mid-line write only takes effect on the following line.

Fixing this means turning the per-line renderers into catch-up renderers: keep a
"rendered up to x" pointer per line, render the pending span whenever an IO write
that the PPU reads lands mid-line (the batched sync already flushes before every
IO write, so `ppu_cyc` is exact at that point), and render the rest at hblank.
None of the dev-roms need it, which is why they are pixel-exact today.

## Current status (probe suite)

* CPU conformance (`probe/gentiming.py`, `probe/gencpu.py`) and all BG/window/
  blend PPU sweeps: exact.
* OBJ sweeps with randomised OAM still differ (50-650 px/frame). Every isolated
  OBJ cost measured matches, but with ~66 randomly-configured objects the
  reference has >=138 more cycles of budget left on some lines, so something
  about the combination is still missing.
* dev-roms video: anguna, another-world, trogdor, xniq exact for 900 frames;
  meteorain differs on 3 transient frames out of 900 (a mid-frame palette write
  lands about half a frame late, so the game's loading screen fades one frame
  behind).
* dev-roms audio: another-world, trogdor, meteorain, xniq sample-exact for 600
  frames; anguna diverges after a sound-DMA restart (see the FIFO notes above).
* Every audio probe (PSG duty/volume/panning, wave, noise, DirectSound at seven
  sample rates, envelopes, length counters) is sample-exact.
