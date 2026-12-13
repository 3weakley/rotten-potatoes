#!/usr/bin/env bash
# Build a Workshop/ModLoader zip whose root is
# mods-unpacked/FastEddie-RottenPotatoes/...

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MOD_NAME="FastEddie-RottenPotatoes"
MOD_DIR="${ROOT}/${MOD_NAME}"
DIST_DIR="${ROOT}/dist"
OUT="${DIST_DIR}/${MOD_NAME}.zip"

if [[ ! -d "${MOD_DIR}" ]]; then
  echo "Missing mod folder: ${MOD_DIR}" >&2
  exit 1
fi

if [[ ! -f "${MOD_DIR}/manifest.json" ]]; then
  echo "Missing manifest: ${MOD_DIR}/manifest.json" >&2
  exit 1
fi

STAGING="$(mktemp -d)"
cleanup() {
  rm -rf "${STAGING}"
}
trap cleanup EXIT

mkdir -p "${STAGING}/mods-unpacked"
cp -a "${MOD_DIR}" "${STAGING}/mods-unpacked/${MOD_NAME}"

# Drop OS junk if a working copy picked any up. The repo tree is left alone.
find "${STAGING}" \( -name '.DS_Store' -o -name 'Thumbs.db' -o -name 'Desktop.ini' \) -delete

mkdir -p "${DIST_DIR}"
rm -f "${OUT}"

(
  cd "${STAGING}"
  zip -r -X "${OUT}" "mods-unpacked"
)

echo "Wrote ${OUT}"
