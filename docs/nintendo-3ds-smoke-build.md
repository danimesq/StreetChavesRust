# 🌈 StreetChavesRust on Nintendo 3DS

**Status:** the StreetChaves consumer connects the real fight simulation, two-display presentation, the original Pascal asset tree bundled in RomFS, and Foundation's generic WAV/NDSP backend. Cross-build and Makerom packaging are CI-validated; physical-device testing remains a separate gate.

## 🌈 What the 3DS executable does

The binary street-chaves-3ds-smoke is no longer just a rectangle/CLI smoke test. It:

- Creates the actual FightSimulation using the existing combat runtime and fixed 28 ms tick scheduler.
- Starts Chaves as P1 and Quico as a CPU-controlled P2.
- Uses the existing StreetChaves fight presentation bridge to render the current simulation snapshot.
- Shows the fight, stage and HUD on the upper 400×240 screen.
- Shows a different compact combat panel on the lower 320×240 touchscreen: fighter names, health, charge, tick count and a control legend.
- Loads the original Pascal stage, fighter spritesheets, INI pivots, effects, fight music, sound effects and Quico voice banks from the bundled RomFS by default.
- Allows a matching SD-card game folder to override the embedded assets for local mods.
- Falls back to the built-in training stage and vector fighters only when neither the SD override nor bundled RomFS contains the original resources.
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

The CI checks out the canonical Pascal project [OpenStreetChaves](https://github.com/danimesq/OpenStreetChaves) at revision e1b025c35ecbc2b14d8635564aafd23c2107d3d1 and stages the original runtime folders under romfs:/game/. The package contains the same relative tree expected by Dados/Recursos.ini, including:

~~~text
Dados/
Animacoes/
Cenarios/
Efeitos/
Embutidos/
Falas/
Lutadores/
Musicas/
Rostos/
Sons/
~~~

This includes the original BMP sprite sheets and stages, animation/effect images, INI and ROT data, music, sound effects and voice clips. The stage/fighter test loads stage 1, Chaves (C01) and Quico (C04), so it no longer depends on a manually populated SD card.

The default resource root is romfs:/game. A matching folder at sdmc:/3ds/StreetChaves/game takes precedence as a mod/override location. The desktop SDL3 executable is unchanged: it continues to read the original project folders from the working directory or from the explicit --game-root argument.

The first 3DS bundle intentionally uses the original BMP assets. The optional 3× PNG HD/ set is not loaded by the current 3DS presentation path, and the standalone Fontes/ atlases are not included because the 3DS smoke does not yet implement the original text-atlas renderer. This avoids shipping unused data and the separately noted Comic Sans MS atlas. The upstream LICENSE is included with the bundled tree; third-party media still retains any separate rights or conditions that apply to it.

For NDSP sound output, the console also needs the DSP firmware dump at sdmc:/3ds/dspfirm.cdc. Use DSP1 on your own 3DS to dump it. This private console firmware is never copied into RomFS, committed, or uploaded by CI. Without it, the game and both screens still run, but sound output is unavailable.

## 🌈 Build

Install devkitPro's 3DS toolchain and Rust3DS tooling:

~~~sh
sudo dkp-pacman -S 3ds-dev 3dstools

# 3dstools supplies 3dsxtool (used by cargo-3ds for the .3dsx).
# Makerom's separate RomFS archive step uses dnasdw/3dstool v1.2.6:
curl -fL https://github.com/dnasdw/3dstool/releases/download/v1.2.6/3dstool_linux_x86_64.tar.gz -o /tmp/3dstool.tar.gz
mkdir -p /tmp/3dstool && tar -xzf /tmp/3dstool.tar.gz -C /tmp/3dstool
export THREEDSTOOL="$(find /tmp/3dstool -type f -name 3dstool -print -quit)"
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
- PICA200/citro3d acceleration, stereo rendering, persistent save data, the optional HD PNG image set and the original text-atlas renderer remain future work.
- No physical-device execution result is claimed until the .3dsx has been run on an actual console.

## 🌈 .3dsx, .cia and cartridge-style .3ds

Rust3DS's cargo-3ds build creates a .3dsx homebrew executable from the target ELF. A .3ds file is a CCI/NCSD container, so it requires an additional Makerom packaging step. Makerom can also create an installable CIA container.

A helper is included:

~~~sh
cargo +nightly 3ds build \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release

# Stage the canonical Pascal runtime folders first (or use the same folders locally).
bash scripts/stage-nintendo-3ds-romfs.sh ../OpenStreetChaves

# Requires Makerom and 3dstool on PATH.
bash scripts/package-nintendo-3ds-images.sh
~~~

It looks for Cargo's target ELF and produces:

~~~text
dist/3ds-images/street-chaves-3ds-smoke.3ds
dist/3ds-images/street-chaves-3ds-smoke.cia
~~~

The helper first builds a RomFS binary from the staged romfs/ directory with dnasdw/3dstool (separate from devkitPro's 3dstools/3dsxtool package), then passes that binary to Makerom with -romfs for both CCI and CIA outputs. The CI also builds Makerom and 3dstool, and uploads the .3dsx, .3ds and .cia artifacts. It can optionally use the SMDH metadata emitted alongside the ELF and a caller-supplied banner BNR.

A CCI .3ds image is a game-card container, but a test-target CCI is not a retail-signed Nintendo cartridge. Makerom documents the retail target as incomplete; this flow does not create production-signed game cards or authorize writing to a factory cartridge. For normal homebrew use, .3dsx remains the simplest route; a test-target CIA is the installable-package route for an appropriately configured homebrew environment.

- [cargo-3ds](https://github.com/rust3ds/cargo-3ds)
- [Makerom formats and target modes](https://github.com/3DSGuy/Project_CTR/blob/master/makerom/README.md)
- [NCSD/CCI format](https://www.3dbrew.org/wiki/NCSD)


Makerom test images are generated only if the CCI and CIA packaging step succeeds; the `.3dsx` artifact is uploaded first and remains available independently.
