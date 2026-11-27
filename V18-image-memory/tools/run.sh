#!/bin/bash
# run.sh <mode> <label>: install release APK, launch, screenshot + meminfo, collect V18 logs.
A="adb -s ${SERIAL:-emulator-5556}"; M=$1; L=${2:-$1}; OUT="$(dirname "$0")/../results/$L"; mkdir -p "$OUT"
PKG=dev.debo.v18.photo_lab
$A uninstall $PKG >/dev/null 2>&1; $A install -r "$(dirname "$0")/../app/build/app/outputs/flutter-apk/app-release.apk" >/dev/null
$A shell settings put system screen_off_timeout 2147483647; $A shell input keyevent KEYCODE_WAKEUP; $A shell wm dismiss-keyguard
$A logcat -c; $A logcat -s flutter:I > "$OUT/raw.txt" & LC=$!
$A shell am start -n $PKG/.MainActivity >/dev/null
sleep 7; $A exec-out screencap -p > "$OUT/1-first-screen.png"; $A shell dumpsys meminfo $PKG > "$OUT/meminfo-first.txt"
sleep 11; $A shell dumpsys meminfo $PKG > "$OUT/meminfo-bottom.txt"; $A exec-out screencap -p > "$OUT/2-bottom.png"
for i in $(seq 1 30); do grep -q V18DONE "$OUT/raw.txt" && break; sleep 1; done
$A shell dumpsys meminfo $PKG > "$OUT/meminfo-end.txt"
kill $LC; grep -E "V18(MEM|FRAMES|DONE)" "$OUT/raw.txt" | grep -v " tick " | sed 's/^.*V18/V18/' > "$OUT/log.txt"
grep -E "V18SHOWN" "$OUT/raw.txt" | sed 's/^.*V18/V18/' > "$OUT/shown.txt"
for f in first bottom end; do echo "$f: $(grep -E 'TOTAL PSS|TOTAL RSS|Graphics:|Native Heap:' $OUT/meminfo-$f.txt | tr -s ' ' | tr '\n' '|')"; done
cat "$OUT/log.txt"; echo "shown: $(wc -l < $OUT/shown.txt), last: $(tail -1 $OUT/shown.txt)"
grep " tick " "$OUT/raw.txt" | sed 's/^.*V18/V18/' | awk '{print $4,$5,$8,$9}' | sort -t= -k4 | tail -1
