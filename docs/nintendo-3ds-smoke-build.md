# 🌈 StreetChavesRust on Nintendo 3DS

**Status:** the StreetChaves consumer now connects the real fight simulation, two-display presentation and Foundation's generic WAV audio banks. The target cross-build and physical-device test remain separate validation gates.

## 🌈 What the 3DS executable does

The binary street-chaves-3ds-smoke is no longer just a rectangle/CLI smoke test. It:

- Creates the actual FightSimulation using the existing combat runtime and fixed 28 ms tick scheduler.
- Starts Chaves as P1 and Quico as a CPU-controlled P2.
- Uses the existing StreetChaves fight presentation bridge to render the current simulation snapshot.
- Shows the fight, stage and HUD on the upper 400×240 screen.
- Shows a different compact combat panel on the lower 320×240 touchscreen: fighter names, health, charge, tick count and a control legend.
- Loads the user's local Pascal stage, fighter spritesheets, fighter INI metadata, effect sprites, music and WAV banks when the configured game-data directory is present.
- Falls back to the built-in training stage and vector fighters when original game data is not present.
- Routes local WAV resources through Foundation's shared decoder and the 3DS NDSP backend.

The lower screen is intentionally a separate view of the same fight state, not a duplicate of the upper image.

## 🌈 Controls

| 3DS control | Action |
|---|---|
| D-pad / Circle Pad | Move and direction input |
| A | Punch |
| B | Kick |
| X | Strong attack |
| Y | Special/action slot |
| L | Preview Quico victory voice A |
| R | Preview Quico victory voice B |
| START | Exit |

L/R use the existing Pascal victory voice bank for character 4 (Quico). These buttons are auxiliary previews and are not part of the four main combat slots.

## 🌈 Local game data and audio

The executable looks for the user's own game data at:

~~~text
sdmc:/3ds/StreetChaves/game/
~~~

The directory should contain the original resource layout, including files referenced by Dados/Recursos.ini and fighter/stage metadata such as:

~~~text
Dados/Recursos.ini
Dados/Jogo.ini
Dados/Lutadores/C01.ini
Dados/Lutadores/C04.ini
Dados/Cenarios/Cenario-01.ini
Lutadores/
Cenarios/
Efeitos/
Sons/
Musicas/
Falas/
~~~

The actual filenames and numbering are read from Recursos.ini, C01.ini, C04.ini, Som.ini, Chaves.ini and the selected stage INI. The test selects stage 1, Chaves (C01) and Quico (C04).

For NDSP sound output, the console also needs the DSP firmware dump at sdmc:/3ds/dspfirm.cdc. Use DSP1 on your own 3DS to dump it. Without the firmware, the game and both screens still run but sound output is unavailable. Without the local game folder, the executable uses vector fighters and a training stage and has no original game voices/music to play.

The repository does not package extracted sprites, music, voices or DSP firmware. The executable reads the user's local files at runtime.

## 🌈 Build

Install devkitPro's 3DS toolchain and Rust3DS tooling:

~~~sh
sudo dkp-pacman -S 3ds-dev
rustup toolchain install nightly
cargo install --locked cargo-3ds
~~~

Build from the StreetChavesRust repository root:

~~~sh
cargo +nightly 3ds build \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release
~~~

Expected file:

~~~text
target/armv6k-nintendo-3ds/release/street-chaves-3ds-smoke.3dsx
~~~

With the 3DS homebrew network loader active, it can also be sent using:

~~~sh
cargo +nightly 3ds run \
  --address <3DS-IP> \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release
~~~

Or copy the .3dsx to a folder such as sd:/3ds/StreetChavesRust/ and launch it through Homebrew Launcher. START exits.

## 🌈 What is still not complete

- The simulation is connected, but this is not yet the complete original game port. Campaign menus, attract mode, character select and all original game states are not yet wired into this 3DS binary.
- The default fighter fallback is vector art. Original sprites require the user's local files and still need visual hardware validation.
- NDSP PCM playback is implemented at the Foundation host layer. Original music and voices require local WAVs and the DSP firmware dump.
- PICA200/citro3d acceleration, stereo rendering, persistent save data and RomFS packaging remain future work.
- No physical-device execution result is claimed until the .3dsx has been run on an actual console.

## 🌈 .3dsx, .cia and cartridge-style .3ds

Rust3DS's cargo-3ds build creates a .3dsx homebrew executable from the target ELF. A .3ds file is a CCI/NCSD container, so it requires an additional Makerom packaging step. Makerom can also create an installable CIA container.

A helper is included:

~~~sh
cargo +nightly 3ds build \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release

# Requires 3DSGuy/Project_CTR makerom on PATH.
bash scripts/package-nintendo-3ds-images.sh
~~~

It looks for Cargo's target ELF and produces:

~~~text
dist/3ds-images/street-chaves-3ds-smoke.3ds
dist/3ds-images/street-chaves-3ds-smoke.cia
~~~

The helper uses Makerom's **test target** (-target t) and the default homebrew access-descriptor template. It can optionally use the SMDH metadata emitted alongside the ELF and a caller-supplied banner BNR. The helper is not part of the successful cross-build CI yet; run it on a host with Makerom installed to verify your packaging environment.

A CCI .3ds image is a game-card container, but a test-target CCI is not a retail-signed Nintendo cartridge. Makerom documents the retail target as incomplete; this flow does not create production-signed game cards or authorize writing to a factory cartridge. For normal homebrew use, .3dsx remains the simplest route; a test-target CIA is the installable-package route for an appropriately configured homebrew environment.

- [cargo-3ds](https://github.com/rust3ds/cargo-3ds)
- [Makerom formats and target modes](https://github.com/3DSGuy/Project_CTR/blob/master/makerom/README.md)
- [NCSD/CCI format](https://www.3dbrew.org/wiki/NCSD)


Makerom test images are generated only if the CCI and CIA packaging step succeeds; the `.3dsx` artifact is uploaded first and remains available independently.
