#!/bin/zsh
# usage: run.sh <name> <srcdir>
set -u
D=${DART:-dart}
L=$(cd "$(dirname "$0")" && pwd)
N=$1; S=$L/src/$2; W=$L/work/$N; R=$L/results/$N
rm -rf $W $R; mkdir -p $W $R
/bin/cp -R $S/. $W/; cd $W; git init -q; git add -A; git -c user.email=x@x -c user.name=x commit -qm base
$D pub get > $R/pubget-before.txt 2>&1; echo "pubget-before exit $?" >> $R/summary.txt
$D analyze > $R/analyze-before.txt 2>&1; echo "analyze-before exit $? $(tail -1 $R/analyze-before.txt)" >> $R/summary.txt
if [ -d test ]; then $D test -r compact > $R/test-before.txt 2>&1; echo "test-before exit $? $(tail -1 $R/test-before.txt)" >> $R/summary.txt; fi
/usr/bin/time -p $D migrate --dry-run --target-sdk=3.14.0 > $R/dryrun.txt 2> $R/dryrun-err.txt; echo "dryrun exit $?" >> $R/summary.txt
/usr/bin/time -p $D migrate --apply --target-sdk=3.14.0 --step=all > $R/apply.txt 2> $R/apply-err.txt; echo "apply exit $?" >> $R/summary.txt
git diff --stat > $R/diffstat.txt; git diff > $R/diff.patch; echo "diff $(tail -1 $R/diffstat.txt)" >> $R/summary.txt
$D pub get > $R/pubget-after.txt 2>&1; echo "pubget-after exit $?" >> $R/summary.txt
$D analyze > $R/analyze-after.txt 2>&1; echo "analyze-after exit $? $(tail -1 $R/analyze-after.txt)" >> $R/summary.txt
if [ -d test ]; then $D test -r compact > $R/test-after.txt 2>&1; echo "test-after exit $? $(tail -1 $R/test-after.txt)" >> $R/summary.txt; fi
cat $R/summary.txt
