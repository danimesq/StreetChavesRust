# Dual-target architecture: modern Rust and Sega Master System

Status: architectural proposal, 28 November 2026.

## Purpose

StreetChavesRust is the modern implementation of Street Chaves. The separate
Street Chaves SMS repository is the existing, working Sega Master System ROM
hack and the home of the incremental Rust-to-Z80 migration.

The long-term opportunity is to let both projects share verified game-domain
knowledge and selected source-level logic while producing distinct,
hardware-appropriate outputs:

- modern native builds, with their existing graphics, audio and runtime;
- a real Sega Master System cartridge ROM, executing Z80 machine code.

This document defines a direction. It does **not** claim that an SMS backend,
Rust-to-Z80 compiler integration, shared game-core crate, or dual-target asset
pipeline already exists.

## Repository boundaries

Keep the projects independently buildable.

| Project | Owns |
|---|---|
| StreetChavesRust | Modern game implementation, modern runtime, modern target integration |
| street-chaves-hack-sms | Existing SMS ROM hack, ROM patching, reverse-engineering evidence, incremental SMS Rust migration |
| ImpossibleEngine | Authoring/editor experience, project model, scenes/events, shared intermediate representation |
| RustMultiConsoleFoundation | Platform SDK contracts, target profiles, toolchains, backends, build orchestration and validation |

StreetChavesRust must not become a prerequisite for building the SMS ROM. The SMS
repository must remain usable without ImpossibleEngine. Shared crates may be
introduced only after their ownership, API, licensing and independent-build
requirements are clear.

## Shared game core: share semantics, not hardware assumptions

A future `game-core` may contain deterministic, platform-neutral rules that
can be proven equivalent across targets:

- fighter identity and roster metadata;
- move/state definitions;
- command recognition and state transitions;
- combat rules, damage and round progression;
- deterministic random-number interfaces;
- input intent and semantic actions;
- animation state identifiers and event semantics.

The core should not directly depend on SDL, a window system, a renderer, a
sound device, a filesystem, or SMS hardware registers.

The core must also avoid assuming capabilities that are unsuitable for a
small Z80 target. In particular, keep the portable subset bounded and
explicit: fixed-width integer arithmetic, fixed-capacity data where practical,
explicit state, deterministic update order, and no requirement for heap
allocation or floating-point support in the SMS execution path.

Not every modern subsystem needs to be shared. Rendering, audio playback,
resource loading, frame pacing, memory layout and hardware access belong to
target-specific adapters. A target may provide a specialized implementation
when the shared abstraction would be inefficient or semantically misleading.

## Target-specific asset variants

Maintain one logical identity for an asset while allowing multiple physical
representations.

Example:

```text
assets/
  source/
    chaves/
      idle/
      walk/
      attacks/
  variants/
    modern/
      sprites/
      audio/
    sms/
      tiles/
      palettes/
      animation-layouts/
      psg-patterns/
```

This is an illustrative organization, not a required directory migration.

### Graphics

The modern target may use full-color textures, larger frame sizes and flexible
animation. The SMS target requires a dedicated conversion pipeline that
accounts for:

- 8x8 tiles and the SMS 4bpp planar representation;
- the hardware's CRAM palette organization and color precision;
- tile deduplication and tile-index limits;
- background/name-table versus hardware-sprite composition;
- sprite dimensions, per-line limits and flicker constraints;
- VRAM placement, banked ROM asset access and transfer timing;
- animation frame packing and the game's existing composite-frame format.

A resize or palette reduction alone is not a valid SMS conversion. The converter
must emit target-ready tile data, palette data, frame/layout metadata and
validation reports. Keep canonical source art lossless and never overwrite it
with a target conversion.

### Audio

The modern target may use SDL3 or another supported host audio backend. The
SMS target must use the Master System PSG capabilities and timing model.

A future audio intermediate representation may describe notes, durations,
instrument/envelope intent, noise modes and effects. Separate renderers can
produce modern audio and SMS PSG register/event streams. A sample-based sound
cannot be assumed to have a faithful PSG equivalent: require an authored
substitute, a documented approximation, or an explicit unsupported result.

## Target capability contract

The build should select a named target profile rather than scatter platform
conditionals through game logic.

Illustrative targets:

- `linux-x86_64`
- `web-wasm`
- `sms-sega-mapper`

A profile describes verified hardware/build constraints and project budgets.
Unknown hardware values remain unknown; do not invent limits. Diagnostics must
distinguish a hardware limit, a conservative project budget and a missing
backend implementation.

For SMS, the profile eventually needs verified values for CPU clock/timing,
ROM mapper and bank layout, address-space reservations, RAM, VRAM, CRAM,
display mode, tile/sprite limits, controller ports and PSG behavior. Cite the
hardware documentation or repository traces used to establish each value.

## Build flow

The intended SMS build path is:

1. Resolve a target profile and validate project features.
2. Lower portable game semantics into an SMS-compatible subset.
3. Convert target-specific sprites, tilemaps, palettes and audio patterns.
4. Compile supported Rust source into Z80 machine code using an evaluated
   Rust-to-Z80 code generator (the current research candidate is rustz80).
5. Assemble/link startup code, hardware shims and generated routines using a
   verified Z80/SMS toolchain such as WLA-DX where appropriate.
6. Place code and assets into explicit ROM banks and emit the correct cartridge
   structure.
7. Run static budget checks and execute the ROM in an SMS verification
   environment.
8. Compare behavior against reference traces and the known-good original ROM.

This is a future Foundation backend flow, not functionality currently supplied
by StreetChavesRust.

## Compatibility and proof requirements

A successful compile is not proof of a working game. Acceptance requires:

- the output is a genuine SMS ROM, not a host executable or emulator wrapper;
- the ROM boots in at least one independently maintained SMS emulator;
- gameplay reaches attract/title, character select, VS and an actual match;
- scripted input produces deterministic, comparable state transitions;
- graphics, palette, bank mapping and audio behavior are validated separately;
- memory, bank placement, frame timing and interrupt assumptions are checked;
- any replaced original routine preserves its calling convention and observable
  behavior, or has a documented intentional change.

Keep the existing ROM and Python pipeline as the reference while replacements
are unproven. Track migrated routines individually, including source address,
bank, ABI, timing assumptions, test evidence and rollback boundary.

## Migration sequence

1. Continue the SMS repository's Rust host-tooling migration without changing
   the known-good ROM output.
2. Establish a Rust SMS verification harness and compare it with the existing
   Python model.
3. Prove a minimal Rust-to-Z80 routine in a standalone test cartridge.
4. Replace one isolated routine in a copy/patch of the existing game ROM.
5. Identify portable game rules and extract only proven shared logic.
6. Build SMS-specific sprite, palette, animation and PSG asset variants.
7. Add a Foundation-managed SMS target profile and build backend.
8. Connect ImpossibleEngine projects only after the independent pipeline works.

## Rights and provenance

Do not copy ROM images, extracted copyrighted art/audio, or derivative assets
between repositories merely because the technical pipeline can process them.
Every imported asset needs a provenance and license review. Keep original ROMs
out of source control and follow the SMS repository's existing distribution
policy. Shared code and shared asset metadata do not grant rights to redistribute
the original game's audiovisual content.

## Related architecture

- [Street Chaves SMS Rust migration plan](https://github.com/danimesq/street-chaves-hack-sms/blob/main/docs/RUST-PORT-PLAN.md)
- [ImpossibleEngine retro-console targets and shared IR](https://github.com/danimesq/ImpossibleEngine/blob/main/docs/RETRO-CONSOLE-TARGETS-AND-SHARED-IR.md)
- [RustMultiConsoleFoundation SMS/Z80 backend plan](https://github.com/danimesq/RustMultiConsoleFoundation/blob/main/docs/sms-z80-backend-and-multiconsole-toolchains.md)

## Non-goals

- Rewriting the SMS ROM in one step.
- Replacing the existing SMS hack with a new clean-room game runtime by default.
- Making StreetChavesRust depend on the SMS repository at build time.
- Claiming all Rust code can be compiled to Z80.
- Forcing identical visuals, audio or timing across modern and SMS targets.
