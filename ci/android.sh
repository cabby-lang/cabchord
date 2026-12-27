#!/bin/bash
# CabChord on Android, in the emulator (CI's android job): installed and
# started (its test hook, CABCHORD_TELL, saying what it does); a new chart
# (Ctrl+N), its title typed, back to its chart; its PDF shared (Ctrl+E:
# Android's share sheet, which shows); back to the songs, listed. Its
# screens shown in the log as text (by Cabby's tests/android/look.py), and
# checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabchord
APK=cabchord.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
adb logcat -c
adb shell am start -W -n "$PKG/org.cabby.app.CabbyActivity" -e CABCHORD_TELL 1
sleep 12
adb exec-out screencap -p > shots/android-songs.png
echo "--- the songs"
python3 "$LOOK" shots/android-songs.png || true
# a new chart: its details, the title's box with the keys
adb shell input keycombination KEYCODE_CTRL_LEFT KEYCODE_N
sleep 3
# (its first letter brings the phone's keyboard up, which takes the rest)
adb shell input text "S"
sleep 2
adb shell input text "unrise"
sleep 2
adb exec-out screencap -p > shots/android-details.png
echo "--- its details"
python3 "$LOOK" shots/android-details.png || true
# back: its chart (Back closes the keyboard first, then goes back)
adb shell input keyevent KEYCODE_BACK
sleep 2
adb shell input keyevent KEYCODE_BACK
sleep 3
adb exec-out screencap -p > shots/android-write.png
echo "--- its chart, to write"
python3 "$LOOK" shots/android-write.png || true
# its PDF shared: Android's share sheet
adb shell input keycombination KEYCODE_CTRL_LEFT KEYCODE_E
sleep 5
adb exec-out screencap -p > shots/android-share.png
echo "--- the share sheet"
python3 "$LOOK" shots/android-share.png || true
adb shell input keyevent KEYCODE_BACK
sleep 3
adb shell input keyevent KEYCODE_BACK
sleep 3
adb exec-out screencap -p > shots/android-songs-after.png
echo "--- the songs, after"
python3 "$LOOK" shots/android-songs-after.png || true
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG|AndroidRuntime| F DEBUG" shots/android-logcat.txt | grep -v "glBind" | tail -40
fail=0
adb shell pidof "$PKG" >/dev/null && echo "ok: it runs" || { echo "MISSING: it isn't running"; fail=1; }
for want in "screen songs, songs 0" "screen details" "screen write, S" "sharing /.*/shared/S[a-z]*\.pdf" "sharing /.* as application/pdf" "screen songs, songs 1"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
exit $fail
