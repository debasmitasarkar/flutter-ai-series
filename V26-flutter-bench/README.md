# V26: Reading the Flutter Bench leaderboard

Data and script for the article "Every AI Agent Failed Flutter's Firebase Login Test".

- `leaderboard.csv`: the 22 rows of the Flutter Bench leaderboard, copied from https://flutter.dev/flutterbench (run published 2026-12-10, Flutter 3.50.0-0.1.pre, K = 5).
- `tasks.csv`: the 14 tasks with pass rate and average score, from https://flutter.dev/flutterbench/insights.
- `bin/read_board.dart`: sorts the setups by how many tasks passed all five tries, then by cost.

```
dart run bin/read_board.dart
```

All numbers belong to the Flutter team's published run. Nothing here reruns the benchmark; its tasks and graders are private.
