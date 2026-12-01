#!/bin/zsh
# Builds one_app once per plugin with AGP 10 defaults (no android.builtInKotlin / android.newDsl opt-outs).
# usage: per_plugin.sh pkg1 pkg2 ...   -> results/per_plugin.tsv
F=${FLUTTER:-$HOME/fvm/versions/3.50.1/bin/flutter}
cd "${0:A:h}/one_app"
mkdir -p ../results/per_plugin
for p in "$@"; do
  /bin/cp pubspec.yaml.base pubspec.yaml
  $F pub add $p > /dev/null 2>&1
  ver=$(grep -A0 "^  $p:" pubspec.yaml | awk '{print $2}')
  (cd android && ./gradlew :app:assembleDebug --console=plain > ../../results/per_plugin/$p.log 2>&1)
  rc=$?
  why=$(grep -m1 -A1 "What went wrong" ../results/per_plugin/$p.log | tail -1 | cut -c1-160)
  print -- "$p\t$ver\t$rc\t$why" >> ../results/per_plugin.tsv
done
