#!/usr/bin/env bash
# Renders the project's images from their sources with a headless Chromium
# browser. Set CHROME to the browser binary if it isn't found.
#
#   icons/icon.svg               -> icons/icon-{32,48,128}.png, store/logo-1024.png,
#                                   store/icon-128.png (Chrome Web Store icon, 96px art + 16px margin)
#   icons/icon-16.svg            -> icons/icon-16.png (heavier strokes for the toolbar)
#   store/promo/<name>-WxH.html  -> store/promo/<name>-WxH.png (24-bit, as the stores require)
#   store/screenshots/<name>-WxH.html -> store/screenshots/<name>-WxH.png (24-bit)
#   docs/images/<name>-WxH.html  -> docs/images/<name>.png (2x, for sharp README display)
#
# The promo tiles, store screenshots and README cover load their fonts from
# Google Fonts, so rendering them needs a network connection.
set -euo pipefail

cd "$(dirname "$0")/.."
root=$PWD

if [[ -z "${CHROME:-}" ]]; then
  for candidate in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "$(command -v google-chrome || true)" \
    "$(command -v chromium || true)"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
      CHROME=$candidate
      break
    fi
  done
fi
: "${CHROME:?No Chromium browser found; set CHROME}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# shot <url> <width> <height> <scale> <out.png>
shot() {
  "$CHROME" --headless --disable-gpu --hide-scrollbars \
    --force-device-scale-factor="$4" --default-background-color=00000000 \
    --virtual-time-budget=5000 --window-size="$2,$3" \
    --screenshot="$5" "$1" >/dev/null 2>&1
}

# drop_alpha <file.png>: rewrites an 8-bit RGBA PNG as 8-bit RGB.
drop_alpha() {
  python3 - "$1" <<'PY'
import struct, sys, zlib

path = sys.argv[1]
data = open(path, "rb").read()
chunks, pos = [], 8
while pos < len(data):
    length, kind = struct.unpack(">I4s", data[pos:pos + 8])
    chunks.append((kind, data[pos + 8:pos + 8 + length]))
    pos += length + 12
width, height, depth, color = struct.unpack(">IIBB", chunks[0][1][:10])
if (depth, color) != (8, 6):
    sys.exit(0)  # already without alpha
raw = zlib.decompress(b"".join(body for kind, body in chunks if kind == b"IDAT"))
stride = width * 4
prev, out = bytearray(stride), bytearray()
for y in range(height):
    f = raw[y * (stride + 1)]
    line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
    for i in range(stride):
        a = line[i - 4] if i >= 4 else 0
        b = prev[i]
        c = prev[i - 4] if i >= 4 else 0
        if f == 1: line[i] = (line[i] + a) & 255
        elif f == 2: line[i] = (line[i] + b) & 255
        elif f == 3: line[i] = (line[i] + (a + b) // 2) & 255
        elif f == 4:
            p = a + b - c
            pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
            line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
    out += b"\0" + bytes(v for i, v in enumerate(line) if i % 4 != 3)
    prev = line

def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))

with open(path, "wb") as f:
    f.write(b"\x89PNG\r\n\x1a\n")
    f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)))
    f.write(chunk(b"IDAT", zlib.compress(bytes(out), 9)))
    f.write(chunk(b"IEND", b""))
PY
}

# icon <svg> <size> <padding> <out.png>: the 128px icon keeps a transparent margin,
# as the Chrome Web Store recommends; the small toolbar sizes fill the canvas.
icon() {
  local svg=$1
  shift
  local page="$tmp/icon-$1.html"
  cat >"$page" <<EOF
<!doctype html>
<style>html, body { margin: 0; background: transparent; }
img { display: block; box-sizing: border-box; width: $1px; height: $1px; padding: $2px; }</style>
<img src="file://$root/$svg" alt="">
EOF
  shot "file://$page" "$1" "$1" 1 "$root/$3"
  echo "$3"
}

icon icons/icon-16.svg 16 0 icons/icon-16.png
icon icons/icon.svg 32 0 icons/icon-32.png
icon icons/icon.svg 48 0 icons/icon-48.png
icon icons/icon.svg 128 8 icons/icon-128.png
icon icons/icon.svg 1024 0 store/logo-1024.png
icon icons/icon.svg 128 16 store/icon-128.png

for html in store/promo/*.html store/screenshots/*.html; do
  name=${html%.html}
  size=${name##*-}
  shot "file://$root/$html" "${size%x*}" "${size#*x}" 1 "$root/$name.png"
  drop_alpha "$name.png"
  echo "$name.png"
done

for html in docs/images/*.html; do
  name=${html%.html}
  size=${name##*-}
  png="${name%-*}.png"
  shot "file://$root/$html" "${size%x*}" "${size#*x}" 2 "$root/$png"
  echo "$png"
done
