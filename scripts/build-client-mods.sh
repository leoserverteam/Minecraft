#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODS_DIR="$ROOT_DIR/minecraft-data/mods"
OUT_ZIP="${1:-$ROOT_DIR/minecraft-client-mods.zip}"
OUT_SHA="${OUT_ZIP}.sha256"
STAGE_DIR="$(mktemp -d)"

cleanup() {
    rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

if [ ! -d "$MODS_DIR" ]; then
    echo "Не найдена папка с модами: $MODS_DIR" >&2
    exit 1
fi

shopt -s nullglob
mods=("$MODS_DIR"/*.jar)
if [ ${#mods[@]} -eq 0 ]; then
    echo "В папке $MODS_DIR нет .jar файлов" >&2
    exit 1
fi

mkdir -p "$STAGE_DIR/mods"
cp "${mods[@]}" "$STAGE_DIR/mods/"

if [ -f "$ROOT_DIR/client/README.txt" ]; then
    cp "$ROOT_DIR/client/README.txt" "$STAGE_DIR/README.txt"
fi

rm -f "$OUT_ZIP" "$OUT_SHA"

python3 - "$STAGE_DIR" "$OUT_ZIP" <<'PY'
import os
import sys
import zipfile

stage_dir, out_zip = sys.argv[1], sys.argv[2]

with zipfile.ZipFile(
    out_zip,
    "w",
    compression=zipfile.ZIP_DEFLATED,
    compresslevel=9,
) as archive:
    for current_dir, _, files in os.walk(stage_dir):
        for filename in sorted(files):
            path = os.path.join(current_dir, filename)
            archive.write(path, os.path.relpath(path, stage_dir))
PY

(
    cd "$(dirname "$OUT_ZIP")"
    sha256sum "$(basename "$OUT_ZIP")" > "$(basename "$OUT_SHA")"
)

echo "Создан архив: $OUT_ZIP"
echo "Создана контрольная сумма: $OUT_SHA"
echo "Модов в архиве: ${#mods[@]}"
