#!/usr/bin/env bash
# Builds the app with its widget, runs the UI tests and saves their screenshots.
set -euo pipefail
mkdir -p screenshots build

# DIAG-START
xcodebuild build -project EzanVakti.xcodeproj -scheme EzanVakti -destination 'platform=macOS' -derivedDataPath build/app CODE_SIGN_IDENTITY=- CODE_SIGN_ENTITLEMENTS= -quiet
build/app/Build/Products/Debug/EzanVakti.app/Contents/MacOS/EzanVakti -AppleLanguages "(tr)" -ShowInDock YES > build/app.log 2>&1 &
PID=$!
sleep 12
ps -o pid,%cpu,stat,command -p $PID || true
sample $PID 2 -file build/sample.txt > /dev/null 2>&1 || true
sed -n 1,90p build/sample.txt || true
screencapture -x screenshots/diag.png || true
cat build/app.log
kill $PID || true
# DIAG-END
# The app group needs a development team, so CI runs the app without entitlements.
xcodebuild test -project EzanVakti.xcodeproj -scheme EzanVakti -destination 'platform=macOS' \
  -derivedDataPath build/app -resultBundlePath build/tests.xcresult \
  CODE_SIGN_IDENTITY=- CODE_SIGN_ENTITLEMENTS= -quiet || status=$?

xcrun xcresulttool export attachments --path build/tests.xcresult --output-path build/attachments
python3 - <<'PY'
import json, re, shutil
for test in json.load(open("build/attachments/manifest.json")):
    for file in test["attachments"]:
        # "place_0_<UUID>.png" is the name that the test gave, with a suffix of Xcode.
        name = re.sub(r"_\d+_[0-9A-F-]{36}", "", file["suggestedHumanReadableName"])
        if name.endswith(".png"):
            shutil.copy(f"build/attachments/{file['exportedFileName']}", f"screenshots/{name}")
PY
xcrun xcresulttool get test-results summary --path build/tests.xcresult | grep -A40 failureText || true
ls screenshots
exit "${status:-0}"
