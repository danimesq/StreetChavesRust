#!/usr/bin/env bash
# 🌈 Delegate Nintendo 3DS CCI/CIA packaging to RustMultiConsoleFoundation.
# The .3dsx remains a separate cargo-3ds output.
set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
readonly FOUNDATION_ROOT="${FOUNDATION_CHECKOUT:-${REPO_ROOT}/../RustMultiConsoleFoundation}"
readonly FOUNDATION_MANIFEST="${FOUNDATION_ROOT}/crates/foundation-packaging/Cargo.toml"
readonly CONFIG="${REPO_ROOT}/Foundation3dsPackage.toml"

log() { printf '[3ds-package] %s\n' "$*"; }
die() { printf '[3ds-package] ERROR: %s\n' "$*" >&2; exit 1; }

[[ -f "${FOUNDATION_MANIFEST}" ]] || die "Foundation packaging crate not found: ${FOUNDATION_MANIFEST}. Set FOUNDATION_CHECKOUT."
[[ -f "${CONFIG}" ]] || die "Missing package config: ${CONFIG}"
[[ -s "${REPO_ROOT}/romfs/game/Dados/Recursos.ini" ]] || die "Staged RomFS missing; run scripts/stage-nintendo-3ds-romfs.sh first."
[[ -s "${REPO_ROOT}/target/armv6k-nintendo-3ds/release/street-chaves-3ds-smoke" ]] || die "3DS ELF missing; build with cargo-3ds first."

export MAKEROM="${MAKEROM:-makerom}"
export THREEDSTOOL="${THREEDSTOOL:-3dstool}"
command -v "${MAKEROM}" >/dev/null 2>&1 || die "Makerom not found: ${MAKEROM}"
command -v "${THREEDSTOOL}" >/dev/null 2>&1 || die "dnasdw/3dstool not found: ${THREEDSTOOL}"

log "Delegating RomFS, RSF, CCI and CIA packaging to Foundation at ${FOUNDATION_ROOT}"
cargo run --manifest-path "${FOUNDATION_MANIFEST}" --bin foundation-3ds-packager -- --config "${CONFIG}"

for artifact in "${REPO_ROOT}/dist/3ds-images/street-chaves-3ds-smoke.3ds" "${REPO_ROOT}/dist/3ds-images/street-chaves-3ds-smoke.cia"; do
  [[ -s "${artifact}" ]] || die "Foundation did not produce a non-empty artifact: ${artifact}"
done
ls -lh -- "${REPO_ROOT}/dist/3ds-images/street-chaves-3ds-smoke.3ds" "${REPO_ROOT}/dist/3ds-images/street-chaves-3ds-smoke.cia"
log "These are test-target homebrew images, not retail-signed commercial cartridges."
