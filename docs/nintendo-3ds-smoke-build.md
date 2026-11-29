# 🌈 StreetChavesRust Nintendo 3DS Foundation smoke build

**Status:** consumer smoke application; CI cross-build verified. This is not yet the complete StreetChaves game port.

**Build evidence (2026-11-28):** the dedicated GitHub Actions consumer cross-build completed successfully for `armv6k-nintendo-3ds` and uploaded `street-chaves-3ds-smoke`. This verifies that StreetChavesRust can consume the Foundation 3DS host and produce a valid `.3dsx`. It does not mean the complete fighting game is ported or that the result has been run on physical hardware.

- [Successful StreetChaves 3DS consumer build](https://github.com/danimesq/StreetChavesRust/actions/runs/46206596488)

For a manual SD-card test, copy the downloaded `street-chaves-3ds-smoke.3dsx` to a folder such as `sd:/3ds/StreetChavesRust/` and launch it through Homebrew Launcher. Press START to exit. The audio backend is intentionally unavailable in this slice, so no DSP firmware is required.


## 🌈 Boundary

StreetChavesRust consumes the Nintendo 3DS host from RustMultiConsoleFoundation. This repository does not import the ctru crate, ctru-sys, libctru, citro3d or framebuffer APIs directly.

The optional Cargo feature nintendo-3ds activates the Foundation 3DS host only for target_os = horizon. The street-chaves-3ds-smoke binary is a first consumer test of:
- Foundation host initialization;
- the two display IDs and their independent coordinate spaces;
- Foundation drawing commands on the upper and lower screens;
- normalized touchscreen/button input;
- application lifecycle and VBlank pacing.

It draws an arcade-inspired placeholder composition. It does not yet run the complete fight simulation or load the game's original sprite/audio assets.

## 🌈 Build on a 3DS development host

Install devkitPro's 3DS toolchain and Rust3DS tooling. Follow the [Rust3DS getting-started guide](https://github.com/rust3ds/ctru-rs/wiki/Getting-Started).

~~~sh
sudo dkp-pacman -S 3ds-dev
rustup toolchain install nightly
cargo install --locked cargo-3ds
~~~

Build the consumer smoke app:

~~~sh
cargo +nightly 3ds build \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release
~~~

Expected artifact:

~~~text
target/armv6k-nintendo-3ds/release/street-chaves-3ds-smoke.3dsx
~~~

To send and run it through the Rust3DS 3dslink path, with the console's homebrew network loader active:

~~~sh
cargo +nightly 3ds run \
  --address <3DS-IP> \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release
~~~

## 🌈 Expected display test

- Upper screen: two fighter-like blocks, health bars and a small animated centre marker.
- Lower screen: four independent panels and a touch-position marker.
- START exits the application.

The first successful cross-build proves only that the Rust3DS compiler/linker and dependencies produced a .3dsx. The physical 3DS must still verify framebuffer rotation, color channels, screen swaps, touchscreen coordinates and frame pacing.

## 🌈 Next game integration steps

1. Replace placeholder rectangles with a validated StreetChaves title/select or fight scene.
2. Load a small, legally approved/test asset through Foundation's texture registration API.
3. Connect the normalized 3DS controls to StreetChaves' existing logical input representation.
4. Add NDSP audio through Foundation after DSP initialization/firmware handling is implemented.
5. Only then attempt to compile and run the larger game loop on the target.

The Foundation dependency points to its feat/nintendo-3ds-platform-graphics branch while this implementation is under review. Update it to a released/tagged revision after the Foundation PR is merged.
