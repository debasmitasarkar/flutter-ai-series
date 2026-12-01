# R14: Flutter Packages vs Dart's New Upgrade Tool

Code for the Medium article "Flutter Packages vs Dart's New Upgrade Tool".

- `clone.sh`: clones the six packages at the exact commits used (equatable 8329906, get_it f4c447f, uuid bf552fb, fpdart 27e0576, rxdart d1f3ba6, mocktail d6a96e1) into `src/`.
- `run.sh <name> <dir under src>`: copies a package to `work/<name>`, then runs `dart pub get`, `dart analyze` and `dart test`, `dart migrate --dry-run --target-sdk=3.14.0`, `dart migrate --apply --target-sdk=3.14.0 --step=all`, and analyze + test again. Logs go to `results/<name>/`. Set `DART=` to pick a Dart SDK.

  ```
  ./clone.sh
  DART=~/fvm/versions/3.50.1/bin/dart ./run.sh equatable equatable
  DART=... ./run.sh fpdart fpdart/packages/fpdart
  DART=... ./run.sh rxdart rxdart/packages/rxdart
  DART=... ./run.sh mocktail mocktail/packages/mocktail
  ```
- `results/`: the logs from the runs in the article (dry-run and apply output, analyzer before/after, last lines of each test run, diff stats).

Run with Flutter 3.50.1 / Dart 3.14.0 stable on macOS.

The fpdart test failures come from Dart 3.7 wildcard variables: the tests name the Do-notation helper `_` and call it. Renaming that parameter to `$` (as fpdart's README does) in the 10 test files makes all 1,168 tests pass again. Nothing here is a bug in these packages: they all declare a Dart 3.0 (or 2.12) minimum, where their code is valid.
