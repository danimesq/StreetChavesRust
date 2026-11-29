#!/usr/bin/env bash
# 🌈 Package a previously cross-compiled StreetChaves 3DS ELF as test-target CCI and CIA.
#
# Usage:
#   cargo +nightly 3ds build --bin street-chaves-3ds-smoke --features nintendo-3ds --release
#   bash scripts/package-nintendo-3ds-images.sh
#
# Optional environment variables:
#   CARGO_TARGET_DIR   Cargo target directory (default: ./target)
#   STREET_CHAVES_BIN Binary name (default: street-chaves-3ds-smoke)
#   MAKEROM            Makerom executable (default: makerom from PATH)
#   THREEDSTOOL        Standalone RomFS builder (default: 3dstool from PATH)
#   ROMFS_DIR          Staged RomFS directory (default: ./romfs)
#   SMDH_PATH          Optional SMDH icon/metadata file
#   BANNER_PATH        Optional BNR banner file
#   OUTPUT_DIR         Output directory (default: ./dist/3ds-images)

set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
readonly BIN_NAME="${STREET_CHAVES_BIN:-street-chaves-3ds-smoke}"
readonly TARGET_ROOT="${CARGO_TARGET_DIR:-${REPO_ROOT}/target}"
readonly TARGET_DIR="${TARGET_ROOT}/armv6k-nintendo-3ds/release"
readonly OUTPUT_DIR="${OUTPUT_DIR:-${REPO_ROOT}/dist/3ds-images}"
readonly MAKEROM_BIN="${MAKEROM:-makerom}"
readonly ROMFS_DIR="${ROMFS_DIR:-${REPO_ROOT}/romfs}"
readonly ROMFS_TOOL="${THREEDSTOOL:-3dstool}"

log() {
    printf '[3ds-package] %s\n' "$*"
}

die() {
    printf '[3ds-package] ERROR: %s\n' "$*" >&2
    exit 1
}

# Locate Cargo's native target ELF. cargo-3ds also emits the .3dsx next to it.
ELF_PATH=""
for candidate in \
    "${TARGET_DIR}/${BIN_NAME}" \
    "${TARGET_DIR}/${BIN_NAME}.elf" \
    "${TARGET_DIR}/examples/${BIN_NAME}" \
    "${TARGET_DIR}/examples/${BIN_NAME}.elf"; do
    if [[ -f "${candidate}" ]]; then
        ELF_PATH="${candidate}"
        break
    fi
done

[[ -n "${ELF_PATH}" ]] || die \
    "ELF not found under ${TARGET_DIR}. Build the 3DS binary with cargo +nightly 3ds build first."

command -v "${MAKEROM_BIN}" >/dev/null 2>&1 || die \
    "Makerom was not found. Install 3DSGuy/Project_CTR makerom and put it on PATH (or set MAKEROM=/path/to/makerom)."

command -v "${ROMFS_TOOL}" >/dev/null 2>&1 || die \
    "3dstool was not found. Install devkitPro 3dstools and put it on PATH (or set 3DSTOOL=/path/to/3dstool)."

[[ -f "${ROMFS_DIR}/game/Dados/Recursos.ini" ]] || die \
    "Bundled game resources are missing under ${ROMFS_DIR}/game. Run scripts/stage-nintendo-3ds-romfs.sh first."

mkdir -p -- "${OUTPUT_DIR}"

# Makerom accepts optional SMDH and banner files. cargo-3ds normally emits an
# adjacent .smdh; a custom .bnr may be supplied by the project or caller.
ICON_PATH="${SMDH_PATH:-${ELF_PATH%.*}.smdh}"
BANNER_FILE="${BANNER_PATH:-${REPO_ROOT}/assets/3ds/banner.bnr}"
META_ARGS=()

if [[ -f "${ICON_PATH}" ]]; then
    META_ARGS+=(-icon "${ICON_PATH}")
    log "Using SMDH metadata: ${ICON_PATH}"
else
    log "No SMDH metadata found; Makerom will use its default icon metadata."
fi

if [[ -f "${BANNER_FILE}" ]]; then
    META_ARGS+=(-banner "${BANNER_FILE}")
    log "Using banner: ${BANNER_FILE}"
else
    log "No BNR banner found; packaging without a custom HOME Menu banner."
fi

CCI_PATH="${OUTPUT_DIR}/${BIN_NAME}.3ds"
CIA_PATH="${OUTPUT_DIR}/${BIN_NAME}.cia"
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf -- "${TEMP_DIR}"' EXIT
RSF_PATH="${TEMP_DIR}/${BIN_NAME}.rsf"
ROMFS_BIN="${ROMFS_BIN:-${TEMP_DIR}/romfs.bin}"

log "Building RomFS from ${ROMFS_DIR}"
"${ROMFS_TOOL}" -cvtf romfs "${ROMFS_BIN}" --romfs-dir "${ROMFS_DIR}"
[[ -s "${ROMFS_BIN}" ]] || die "3dstool did not produce ${ROMFS_BIN}"

# Makerom requires an RSF when it builds NCCH directly from an ELF, even when
# -desc supplies the standard access-descriptor template. Keep only the
# metadata and DirectSdmc access this homebrew consumer needs.
cat > "${RSF_PATH}" <<'RSF'
BasicInfo:
  Title: "Street Chaves Rust"
  CompanyCode: "00"
  ProductCode: "CTR-P-SCHR"
  ContentType: Application
  Logo: Homebrew

TitleInfo:
  UniqueId: 0x0409
  Category: Application

Option:
  UseOnSD: true
  FreeProductCode: true
  MediaFootPadding: false
  EnableCrypt: false
  EnableCompress: true

AccessControlInfo:
  FileSystemAccess:
    - DirectSdmc
RSF

log "Input ELF: ${ELF_PATH}"
log "Using homebrew RSF: ${RSF_PATH}"
log "Creating test-target CCI/NCSD image: ${CCI_PATH}"
"${MAKEROM_BIN}" \
    -f cci \
    -o "${CCI_PATH}" \
    -rsf "${RSF_PATH}" \
    -target t \
    -exefslogo \
    -elf "${ELF_PATH}" \
    -romfs "${ROMFS_BIN}" \
    -desc app:4 \
    "${META_ARGS[@]}"

log "Creating test-target installable CIA: ${CIA_PATH}"
"${MAKEROM_BIN}" \
    -f cia \
    -o "${CIA_PATH}" \
    -rsf "${RSF_PATH}" \
    -target t \
    -exefslogo \
    -elf "${ELF_PATH}" \
    -romfs "${ROMFS_BIN}" \
    -desc app:4 \
    "${META_ARGS[@]}"

[[ -s "${CCI_PATH}" ]] || die "Makerom did not produce ${CCI_PATH}"
[[ -s "${CIA_PATH}" ]] || die "Makerom did not produce ${CIA_PATH}"

log "Packaging complete:"
ls -lh -- "${CCI_PATH}" "${CIA_PATH}"
log "These are test-target homebrew images, not retail-signed commercial cartridges."
