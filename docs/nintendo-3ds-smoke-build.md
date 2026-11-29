# 🌈 StreetChavesRust on Nintendo 3DS

**Status:** the StreetChaves consumer connects the fight simulation, dual-display presentation, original Pascal assets in RomFS, and Foundation's generic WAV/NDSP backend. cargo-3ds produces the .3dsx and target ELF; CCI/CIA packaging is delegated to RustMultiConsoleFoundation. Physical-device testing remains a separate gate.

## 🌈 Build the .3dsx

Install devkitPro's 3DS toolchain and Rust3DS:

~~~sh
sudo dkp-pacman -S 3ds-dev 3dstools
rustup toolchain install nightly
cargo install --locked cargo-3ds

cargo +nightly 3ds build \
  --bin street-chaves-3ds-smoke \
  --features nintendo-3ds \
  --release
~~~

The .3dsx is produced independently and remains usable without Makerom.

## 🌈 Package .3ds and .cia through Foundation

StreetChavesRust no longer owns a parallel Makerom/RSF implementation. It provides only target metadata in `Foundation3dsPackage.toml` and invokes the Foundation packager.

Until the Foundation packaging PR is merged, use its implementation branch:

~~~sh
git clone https://github.com/danimesq/RustMultiConsoleFoundation ../RustMultiConsoleFoundation
git -C ../RustMultiConsoleFoundation checkout feat/foundation-3ds-cci-cia-packaging
~~~

Stage the canonical OpenStreetChaves resources and run the wrapper:

~~~sh
bash scripts/stage-nintendo-3ds-romfs.sh ../OpenStreetChaves
MAKEROM=/path/to/makerom \
THREEDSTOOL=/path/to/3dstool \
FOUNDATION_CHECKOUT=../RustMultiConsoleFoundation \
  bash scripts/package-nintendo-3ds-images.sh
~~~

The wrapper checks the staged RomFS, ELF and toolchain, then runs Foundation's `foundation-3ds-packager`. Foundation owns RomFS archive creation, homebrew RSF generation, Makerom invocation and output validation.

CI checks out the same Foundation PR branch, builds and uploads the independent .3dsx, then delegates the .3ds and .cia outputs to Foundation.

Both Makerom outputs use test-target mode. They are homebrew images, not retail-signed commercial cartridges. The CIA is intended for a compatible homebrew installation environment.

## 🌈 Validation still required

- Successful CI compilation of Foundation's packager and actual Makerom packaging.
- Emulator boot/install validation (for example, Azahar).
- Physical-console boot/install testing.
- PICA200/citro3d acceleration, stereo rendering, persistent saves and full original-game menus remain separate work.
