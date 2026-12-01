#!/bin/zsh
# Builds a Flutter Android project three ways and prints pass/fail + warning count for each:
#   default  = what flutter create writes (android.builtInKotlin=false, android.newDsl=false)
#   builtin  = android.builtInKotlin=true (newDsl=false kept)
#   agp10    = both opt-outs removed (AGP 10 behaviour)
# usage: ./try_flags.sh path/to/app/android     (restores gradle.properties at the end)
set -u
cd "$1"
/bin/cp gradle.properties gradle.properties.r13bak
base=$(grep -vE "builtInKotlin|newDsl|added by the Flutter template" gradle.properties.r13bak)
for mode in default builtin agp10; do
  print -r -- "$base" > gradle.properties
  [[ $mode == default ]] && printf "android.newDsl=false\nandroid.builtInKotlin=false\n" >> gradle.properties
  [[ $mode == builtin ]] && printf "android.newDsl=false\nandroid.builtInKotlin=true\n" >> gradle.properties
  ./gradlew clean -q > /dev/null 2>&1
  ./gradlew :app:assembleDebug --warning-mode=all --console=plain > "build-$mode.log" 2>&1
  rc=$?
  print -- "$mode\trc=$rc\twarning lines=$(grep -cE '^w: |^WARNING' build-$mode.log)"
done
/bin/mv gradle.properties.r13bak gradle.properties
