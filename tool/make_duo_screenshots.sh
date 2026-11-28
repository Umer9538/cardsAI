#!/bin/bash
# App Store screenshots for iPhone Duo, framed like the iPhone 6.9" set:
# a headline and one line over the dark ground, the app in a device frame.
#
#   tool/make_duo_screenshots.sh <open|folded> <capture-dir> <out-dir>
#
# Apple's sizes: folded (outer) 1398 x 2034, open (inner) 2853 x 2007 —
# exactly what the Duo simulator captures at, so captures go in unscaled.
# Required for submissions from April 2027; uploading them earlier earns the
# product page's badge. Output is JPEG because App Store Connect refuses any
# image with an alpha channel, and the simulator's PNGs carry one.
#
# Captures come from the gallery test on the Duo simulator, one display at a
# time, with a clean status bar:
#
#   xcrun simctl status_bar <udid> override --time 9:41 --batteryState charged \
#     --batteryLevel 100 --wifiMode active --wifiBars 3 --cellularMode notSupported
#   flutter test integration_test/duo_gallery_test.dart -d <udid> \
#     --dart-define=BACKEND=local \
#     --dart-define="ONLY=scanning,scan result filled,home,analysis,diets all,diet detail,food search,describe meal"
#   # photograph each `>>> SCREEN <name>` with
#   #   xcrun simctl io <udid> screenshot --display=<display-uuid> <dir>/<name>.png
#   xcrun simctl status_bar <udid> clear
#
# Which screens and what each frame says is tool/duo_screenshots.txt, one
# `capture-name|headline|line` per row. Never put "Duo" in a headline: the
# only iPhone Duo rejections reported so far are for the trademark in store
# text, and screenshot captions are store text.
MODE=$1; CAP=$(cd "$2" && pwd); OUT=$3; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LIST="$ROOT/tool/duo_screenshots.txt"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
FONTS="$ROOT/assets/fonts"
if [ "$MODE" = open ]; then W=2853; H=2007; else W=1398; H=2034; fi
i=0
while IFS='|' read -r name head sub; do
  [ -z "$name" ] && continue
  i=$((i+1)); n=$(printf "%02d" $i)
  html="$OUT/$n.html"
  if [ "$MODE" = open ]; then
    # landscape: words across the top, the open display below
    SHOT_H=1500; FS=118; SS=50; PAD_TOP=120; GAP=70
  else
    # portrait: words on top, the folded display below
    SHOT_H=1540; FS=92; SS=40; PAD_TOP=120; GAP=60
  fi
  cat > "$html" <<HTML
<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{font-family:SG;src:url(file://$FONTS/SpaceGrotesk-Bold.ttf);font-weight:700}
@font-face{font-family:SG;src:url(file://$FONTS/SpaceGrotesk-Regular.ttf);font-weight:400}
html,body{margin:0;width:${W}px;height:${H}px;overflow:hidden;background:#0d0d0d}
body{background:radial-gradient(120% 80% at 50% 0%,#2a1d16 0%,#121212 55%,#0b0b0b 100%);
 font-family:SG,sans-serif;color:#fff;display:flex;flex-direction:column;align-items:center}
h1{font-weight:700;font-size:${FS}px;line-height:1.08;margin:${PAD_TOP}px 80px 0;text-align:center;letter-spacing:-0.01em;max-width:$((W-200))px}
p{font-weight:400;font-size:${SS}px;color:#b9b4ae;margin:28px 80px 0;text-align:center;max-width:$((W-260))px}
.dev{margin-top:${GAP}px;padding:22px;border-radius:96px;background:#050505;
 box-shadow:0 0 0 5px #3a3a3a,0 40px 120px rgba(0,0,0,.6)}
.dev img{display:block;height:${SHOT_H}px;border-radius:76px}
</style></head><body><h1>$head</h1><p>$sub</p>
<div class="dev"><img src="file://$CAP/$name.png"></div></body></html>
HTML
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --force-device-scale-factor=1 --window-size=$W,$H --allow-file-access-from-files --virtual-time-budget=2500 \
    --screenshot="$OUT/$n-$name.png" "file://$html" >/dev/null 2>&1
  # No alpha: App Store Connect refuses images with transparency.
  sips -s format jpeg -s formatOptions 95 "$OUT/$n-$name.png" --out "$OUT/$n-$name.jpg" >/dev/null
  rm -f "$OUT/$n-$name.png" "$html"
done < "$LIST"
