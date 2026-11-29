#!/bin/zsh
# App Store screenshots: shoot the screens on the 6.9" and 6.3" simulators, then frame them.
#   tools/appstore/make.sh            # shoot + frame
#   tools/appstore/make.sh frame      # frame the last shots again (after a caption change)
# Needs Secrets.xcconfig with CLAUDE_API_KEY (Say it / Get it are real answers) and the network.
# Output: docs/marketing/appstore/screenshots-6.9 and screenshots-6.3 (PNG, no alpha, store sizes).
set -euo pipefail
cd "$(dirname "$0")/../.."
WORK=${WORK:-${TMPDIR:-/tmp}/gistit-appstore}
mkdir -p "$WORK"
typeset -A SIMS
SIMS=(6.9 "iPhone 18 Pro Max" 6.3 "iPhone 18 Pro")

swift tools/appstore/notice.swift "$WORK/notice.jpg"
swiftc -O tools/appstore/frame.swift -o "$WORK/frame"

if [[ "${1:-}" != "frame" ]]; then
  xcodegen generate -q
  for size in ${(k)SIMS}; do
    dest="platform=iOS Simulator,name=${SIMS[$size]},OS=27.0"
    id=$(xcrun simctl list devices available -j | python3 -c "import json,sys
d=json.load(sys.stdin)['devices']
print(next(x['udid'] for r,l in d.items() if r.endswith('iOS-27-0') for x in l if x['name']=='${SIMS[$size]}'))")
    xcrun simctl boot "$id" 2>/dev/null || true
    # No red spell-check lines under the French in the input fields: the keyboard reads this at boot.
    for domain in com.apple.Preferences com.apple.keyboard.preferences; do
      xcrun simctl spawn "$id" defaults write $domain KeyboardCheckSpelling -bool NO 2>/dev/null || true
      xcrun simctl spawn "$id" defaults write $domain KeyboardAutocorrection -bool NO 2>/dev/null || true
    done
    xcrun simctl shutdown "$id" 2>/dev/null || true
    xcrun simctl boot "$id"
    xcrun simctl status_bar "$id" override --time 9:41 --batteryState charged --batteryLevel 100 \
      --wifiBars 3 --cellularBars 4 --dataNetwork wifi
    xcrun simctl ui "$id" appearance light
    rm -rf "$WORK/$size.xcresult" "$WORK/raw-$size"
    TEST_RUNNER_SCREENSHOT_PHOTO="$WORK/notice.jpg" xcodebuild test -scheme EnglishHelperUITests \
      -destination "$dest" -derivedDataPath "$WORK/dd" \
      -only-testing:EnglishHelperUITests/AppStoreScreenshotUITests -resultBundlePath "$WORK/$size.xcresult" -quiet
    xcrun xcresulttool export attachments --path "$WORK/$size.xcresult" --output-path "$WORK/raw-$size" >/dev/null
    python3 - "$WORK/raw-$size" <<'PY'
import json, os, sys
d = sys.argv[1]
for test in json.load(open(os.path.join(d, "manifest.json"))):
    for a in test["attachments"]:
        name = a["suggestedHumanReadableName"].split("_0_")[0]
        if a["exportedFileName"].endswith(".png"):
            os.replace(os.path.join(d, a["exportedFileName"]), os.path.join(d, name + ".png"))
PY
  done
fi

for size in ${(k)SIMS}; do
  out="docs/marketing/appstore/screenshots-$size"
  rm -f "$out"/*.png(N) "$out"/*.jpg(N)
  grep -v '^#' tools/appstore/captions.tsv | while IFS=$'\t' read -r final raw bold regular; do
    "$WORK/frame" "$WORK/raw-$size/$raw.png" "$out/$final.png" light "$bold" "$regular"
  done
done
echo "done: docs/marketing/appstore/screenshots-6.9, screenshots-6.3"
