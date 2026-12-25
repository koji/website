#!/usr/bin/env bash
# Regenerates the self-hosted font subsets in public/fonts/:
#   PaperMono-subset.woff2    ASCII only, for the tech badges (font-paper)
#   Inter-latin.woff2         Latin Inter, variable weight 400-700
#   NotoSansJP-subset.woff2   Noto Sans JP, only the Japanese glyphs used in src/
# Run this after adding new Japanese copy so the subset includes the new glyphs.
# Requires python3 with fonttools and brotli: pip install fonttools brotli
set -euo pipefail

cd "$(dirname "$0")/.."
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

curl -fsSL -o "$WORK/Inter.ttf" \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/inter/Inter%5Bopsz%2Cwght%5D.ttf"
curl -fsSL -o "$WORK/NotoSansJP.ttf" \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/notosansjp/NotoSansJP%5Bwght%5D.ttf"
curl -fsSL -o "$WORK/PaperMono.ttf" \
  "https://raw.githubusercontent.com/paper-design/paper-mono/main/fonts/variable/PaperMono%5Bwght%5D.ttf"

python3 - "$WORK" <<'PY'
import pathlib
import sys

work = pathlib.Path(sys.argv[1])
root = pathlib.Path('.')
chars = set()
for path in [*root.glob('src/**/*.tsx'), *root.glob('src/**/*.ts'), root / 'index.html']:
    chars |= set(path.read_text(encoding='utf-8'))

ascii_chars = ''.join(chr(c) for c in range(0x20, 0x7F))
symbols = '©·—•←→↗≈●’‘“”–…'
ja = [c for c in chars if 0x3000 <= ord(c) <= 0x30FF or 0x4E00 <= ord(c) <= 0x9FFF]

(work / 'paper-chars.txt').write_text(ascii_chars, encoding='utf-8')
(work / 'inter-chars.txt').write_text(ascii_chars + symbols, encoding='utf-8')
(work / 'ja-chars.txt').write_text(ascii_chars + symbols + ''.join(sorted(set(ja))), encoding='utf-8')
PY

# Pin Inter's optical size and cap the fonts at the weights the site uses.
python3 -m fontTools.varLib.instancer "$WORK/Inter.ttf" opsz=14 wght=400:700 -o "$WORK/Inter-inst.ttf"
python3 -m fontTools.varLib.instancer "$WORK/NotoSansJP.ttf" wght=400:700 -o "$WORK/Noto-inst.ttf"
python3 -m fontTools.varLib.instancer "$WORK/PaperMono.ttf" wght=400:700 -o "$WORK/Paper-inst.ttf"

python3 -m fontTools.subset "$WORK/Inter-inst.ttf" \
  --text-file="$WORK/inter-chars.txt" --layout-features='kern,liga,calt' --no-hinting \
  --flavor=woff2 --output-file=public/fonts/Inter-latin.woff2
python3 -m fontTools.subset "$WORK/Noto-inst.ttf" \
  --text-file="$WORK/ja-chars.txt" --layout-features='kern,liga,calt' --no-hinting \
  --flavor=woff2 --output-file=public/fonts/NotoSansJP-subset.woff2
python3 -m fontTools.subset "$WORK/Paper-inst.ttf" \
  --text-file="$WORK/paper-chars.txt" --layout-features='kern,liga' --no-hinting \
  --flavor=woff2 --output-file=public/fonts/PaperMono-subset.woff2

ls -l public/fonts/Inter-latin.woff2 public/fonts/NotoSansJP-subset.woff2 public/fonts/PaperMono-subset.woff2
