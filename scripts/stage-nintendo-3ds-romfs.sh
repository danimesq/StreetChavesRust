#!/usr/bin/env bash
# 🌈 Stage the canonical Pascal runtime folders into the 3DS read-only RomFS.
#
# Usage:
#   bash scripts/stage-nintendo-3ds-romfs.sh [OpenStreetChaves checkout] [RomFS output]
#
# The directory layout is kept compatible with the paths in Dados/Recursos.ini.

set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
readonly DEFAULT_SOURCE="${REPO_ROOT}/../OpenStreetChaves"
readonly ASSET_SOURCE="${1:-${OPEN_STREET_CHAVES_SOURCE:-${DEFAULT_SOURCE}}}"
readonly ROMFS_ROOT="${2:-${ROMFS_OUTPUT:-${REPO_ROOT}/romfs}}"
readonly GAME_ROOT="${ROMFS_ROOT}/game"
readonly DEFAULT_REVISION="e1b025c35ecbc2b14d8635564aafd23c2107d3d1"
ASSET_SOURCE_REVISION="${ASSET_SOURCE_REVISION:-${DEFAULT_REVISION}}"

log() {
    printf '[3ds-romfs] %s\n' "$*"
}

die() {
    printf '[3ds-romfs] ERROR: %s\n' "$*" >&2
    exit 1
}

[[ -d "${ASSET_SOURCE}" ]] || die "OpenStreetChaves checkout not found: ${ASSET_SOURCE}"
[[ -f "${ASSET_SOURCE}/Dados/Recursos.ini" ]] || die "Missing Dados/Recursos.ini in ${ASSET_SOURCE}"
[[ -f "${ASSET_SOURCE}/LICENSE" ]] || die "Missing upstream LICENSE in ${ASSET_SOURCE}"

# Local development may use a newer checkout; record its exact revision.
if [[ -d "${ASSET_SOURCE}/.git" ]] && command -v git >/dev/null 2>&1; then
    ACTUAL_REVISION="$(git -C "${ASSET_SOURCE}" rev-parse HEAD)"
    if [[ -n "${ACTUAL_REVISION}" ]]; then
        ASSET_SOURCE_REVISION="${ACTUAL_REVISION}"
    fi
fi

# Preserve the original game's resource-relative directory names.
readonly RUNTIME_DIRS=(
    Dados
    Animacoes
    Cenarios
    Efeitos
    Embutidos
    Falas
    Lutadores
    Musicas
    Rostos
    Sons
)

for directory in "${RUNTIME_DIRS[@]}"; do
    [[ -d "${ASSET_SOURCE}/${directory}" ]] || die "Required runtime directory missing: ${directory}"
done

# Fail early if one of the assets used by the 3DS first-fight smoke is absent.
readonly REQUIRED_FILES=(
    Dados/Recursos.ini
    Dados/Jogo.ini
    Dados/Lutadores/C01.ini
    Dados/Lutadores/C04.ini
    Dados/Cenarios/Cenario-01.ini
    Lutadores/C01.bmp
    Lutadores/C04.bmp
    Cenarios/Cenario-01.bmp
    Efeitos/Efeito-001.bmp
    Sons/Som-01.wav
    Musicas/Musica-01.wav
    Falas/Fala-04-a.wav
    Falas/Fala-04-b.wav
)

for file in "${REQUIRED_FILES[@]}"; do
    [[ -s "${ASSET_SOURCE}/${file}" ]] || die "Required game asset missing: ${file}"
done

mkdir -p -- "${ROMFS_ROOT}"
rm -rf -- "${GAME_ROOT}"
mkdir -p -- "${GAME_ROOT}"

for directory in "${RUNTIME_DIRS[@]}"; do
    cp -a -- "${ASSET_SOURCE}/${directory}" "${GAME_ROOT}/"
done

# Keep the source license beside the exact assets shipped in the bundle.
cp -- "${ASSET_SOURCE}/LICENSE" "${GAME_ROOT}/LICENSE"

cat > "${ROMFS_ROOT}/ASSET-PROVENANCE.txt" <<EOF
StreetChaves 3DS RomFS asset provenance
=======================================

Source repository: https://github.com/danimesq/OpenStreetChaves
Source revision: ${ASSET_SOURCE_REVISION}
Embedded path: romfs:/game/

Runtime folders:
${RUNTIME_DIRS[*]}

The original relative paths are preserved for Dados/Recursos.ini.
The upstream LICENSE is copied into game/LICENSE.

Not included in this 3DS runtime slice:
- HD/: optional 3x PNG variants are not consumed by the current 3DS loader.
- Fontes/: the 3DS smoke does not yet load the desktop text atlases; the
  upstream README also records separate licensing concerns for Comic Sans MS.
- source/ and Chaves.idc: development/reverse-engineering material, not runtime assets.

The DSP firmware dump is intentionally not included. Each console must use
its own user-dumped sdmc:/3ds/dspfirm.cdc file for NDSP audio.
EOF

FILE_COUNT="$(find "${GAME_ROOT}" -type f | wc -l | tr -d ' ')"
log "Staged ${FILE_COUNT} runtime files into ${ROMFS_ROOT}"
du -sh -- "${GAME_ROOT}"
log "Embedded game root: ${GAME_ROOT}"
log "Source revision: ${ASSET_SOURCE_REVISION}"
