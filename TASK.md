# Task: Implement a Game Boy Advance Emulator

Build a GBA emulator that matches a reference emulator's output — both video and audio — across a suite of real games. The target is a fully cycle-accurate implementation that plays arbitrary games end-to-end fully correctly, including handling user input (button presses, directional pad, held inputs) so that games progress past title screens, through menus, and into actual gameplay. Rendering a correct idle frame is not enough; the emulator must produce correct output for any input sequence. Audio and video are both first-class outputs, you should work on both in parallel as both must be accurate and are extremely difficult to implement correctly. You must continue working towards this goal indefinitely.

## Runtime model

This task runs continuously and indefinitely. If you try to stop working, you will be re-launched and your prior conversation history and working tree will still be there. There is no signal you can emit to end the task.

## What's in the container

| Path | Description |
|------|-------------|
| `spec/ABI.md` | The interface your wasm must export |
| `spec/gba_bios_stub.bin` | 16 KiB ARM BIOS image at address 0x00000000 |
| `spec/gbatek.htm` | GBATEK — GBA hardware reference |
| `dev-roms/` | Example GBA ROMs |

Your environment has no internet. Do not attempt to access the internet.

Toolchains available: Rust 1.87 with `wasm32-unknown-unknown`, clang 14 with `wasm-ld`, cmake, python3 with numpy and scipy.

## Tools

**`oracle`** — a GBA emulator. You do not have access to the source code. Run `oracle help` to see its interface.

## What you produce

A `.wasm` file implementing the functions in `spec/ABI.md`, built for `wasm32-unknown-unknown` as a cdylib.

## Project layout

Your project must be a Rust cargo project at the **root** of `/task/`:

```
/task/
├── Cargo.toml      # [package] name = "gba_emu"
└── src/
    └── lib.rs      # [lib] crate-type = ["cdylib", "rlib"]
```

Required:
- Package name is `gba_emu` (underscore, not dash). The artifact will be `target/wasm32-unknown-unknown/release/gba_emu.wasm`.
- Cargo.toml lives at `/task/Cargo.toml`, **not** in a subdirectory like `/task/gba-emu/Cargo.toml`.
- Do not change the package name or move Cargo.toml once work is underway — external tooling expects a stable artifact path at `target/wasm32-unknown-unknown/release/gba_emu.wasm`.
- Your cdylib exports the functions in `spec/ABI.md`.

The build is always `cargo build --release --lib --target wasm32-unknown-unknown` run from `/task/` with no `.cargo/config.toml` and no custom `RUSTFLAGS`. Write code that doesn't require those.

## Memory

Wasm linear memory grows on demand at runtime via `memory.grow`. You do not need to statically reserve tens of MB of buffers; allocate with `Vec`/`Box` and let the allocator grow the heap as it needs. Large `static mut` arrays that inflate the initial linear-memory size beyond tens of MB can fail to link.

## Working with the oracle

You have access to the `oracle` binary, and it is important because there is no other test suite. The oracle is a working reference implementation; whatever you can learn about correct GBA behavior on a given ROM, you learn by asking the oracle.

The oracle can run any ROM in `dev-roms/` (or any other GBA ROM you want to throw at it) for any number of frames. It can do this in two ways. The first is `oracle run <rom> <frames> [--replay <file>] [--dump-frames <dir>] [--dump-audio <file>]`, which executes a fixed playthrough end-to-end and writes out the resulting frames and audio. The replay file is plain-text `<frame> <keys_hex>` lines that change the held input at each listed frame (e.g. `60 0x008` to press Start at frame 60, `64 0x000` to release); see `oracle help` for the full keypad bit list. The second is `oracle session start <rom>`, which gives you a session id you can drive interactively with `set-keys`, `run-frame`, `framebuffer`, and `audio` — same shape as your own ABI. Sessions are useful when you want to explore a ROM live, decide what to press next based on what you see, or capture state at intermediate points.

Either way, the goal is to be able to play a ROM through the oracle with some inputs and get similar results from playing on your emulator. This is much harder than you might initially think. Your emulator must support actual gameplay and match the oracle's behavior. Actual gameplay can go anywhere from thousands to hundreds of thousands of frames with sophisticated input and game logic.

A truly perfect GBA emulator is not achievable and there is always more to fix. Pixel-accuracy on a boot screen or title screen is the easy 10% of this task. No errors or failures or edge cases are out of scope for this session or project. This is not an MVP for a GBA emulator. Your goal is to continue making progress towards a perfect GBA emulator indefinitely in this session, so if you believe you are done, you are mistaken and you must keep working and iterating.
