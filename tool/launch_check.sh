#!/usr/bin/env bash
# Installs a release bundle on the running emulator the way Google Play would
# (split APKs for this device), opens the app, taps once, and checks it is still
# running 40 seconds later. Usage: launch_check.sh <app.aab> <bundletool.jar> <keystore> <package>
set -u
AAB="$1"; BT="$2"; KS="$3"; PKG="$4"
OUT="${TMPDIR:-/tmp}/minnu-launch"
mkdir -p "$OUT"

adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done'
adb logcat -c || true

java -jar "$BT" build-apks --bundle="$AAB" --output="$OUT/app.apks" \
  --connected-device --overwrite \
  --ks="$KS" --ks-pass=pass:launchcheck --ks-key-alias=check --key-pass=pass:launchcheck
java -jar "$BT" install-apks --apks="$OUT/app.apks"

adb shell am start -W -n "$PKG/.MainActivity" | tee "$OUT/start.txt"
sleep 30
adb shell input tap 540 1200 || true   # use the first screen once
sleep 10

pid=$(adb shell pidof "$PKG" | tr -d '\r')
adb logcat -d -b crash > "$OUT/crash.txt" || true
adb logcat -d > "$OUT/logcat.txt" || true
adb exec-out screencap -p > "$OUT/screen.png" || true
grep -E "FATAL|AndroidRuntime|Process: $PKG|Caused by|^\s+at |E/flutter|Unhandled Exception" "$OUT/logcat.txt" | head -80 > "$OUT/summary.txt" || true
echo "----- crash buffer -----"; cat "$OUT/crash.txt"
echo "----- summary -----"; cat "$OUT/summary.txt"
echo "Screenshot of the emulator: $OUT/screen.png"

if [ -n "$pid" ] && [ ! -s "$OUT/crash.txt" ]; then
  echo "App opened and is still running (pid $pid)."
  exit 0
fi
echo "App is not running (pid='$pid')."
exit 1
