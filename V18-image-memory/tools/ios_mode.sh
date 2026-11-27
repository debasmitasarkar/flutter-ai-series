#!/bin/bash
# ios_mode.sh <mode>: release build for an iPhone, install, launch, wait, pull tmp/v18.log.
M=$1; D=${IOS_DEVICE:?set IOS_DEVICE to your iPhone id from flutter devices}; L="$(cd "$(dirname "$0")/.." && pwd)"; OUT="$L/results/ios-$M"; mkdir -p "$OUT"
cd "$L/app" && flutter build ios --release --dart-define=MODE=$M > "$OUT/build.txt" 2>&1 || { tail -5 "$OUT/build.txt"; exit 1; }
xcrun devicectl device install app --device $D build/ios/iphoneos/Runner.app > /dev/null 2>&1
xcrun devicectl device process launch --terminate-existing --device $D dev.debo.v18.photoLab > /dev/null 2>&1
sleep 36
xcrun devicectl device copy from --device $D --domain-type appDataContainer --domain-identifier dev.debo.v18.photoLab --source tmp/v18.log --destination "$OUT/raw.txt" > /dev/null 2>&1
grep -E "V18(MEM|FRAMES)" "$OUT/raw.txt" | grep -v " tick " > "$OUT/log.txt"; grep V18SHOWN "$OUT/raw.txt" > "$OUT/shown.txt"; grep " tick " "$OUT/raw.txt" > "$OUT/ticks.txt"
cat "$OUT/log.txt"; grep -q V18DONE "$OUT/raw.txt" && echo DONE || echo "NOT DONE"
echo "shown $(wc -l < $OUT/shown.txt); last: $(tail -1 $OUT/shown.txt)"
echo "peak footprint: $(grep -ho 'footprint=[0-9.]*' $OUT/raw.txt | cut -d= -f2 | sort -n | tail -1) MB"
