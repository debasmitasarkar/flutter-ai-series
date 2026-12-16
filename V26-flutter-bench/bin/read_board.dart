// Reads the Flutter Bench leaderboard (copied from flutter.dev/flutterbench,
// run published 2026-12-10) and answers one question:
// what does a task that passes EVERY time cost on each setup?
import 'dart:io';

const taskCount = 14;

class Setup {
  Setup(this.agent, this.model, this.effort, this.passOnce, this.passAll,
      this.score, this.cost);
  final String agent, model, effort;
  final double passOnce, passAll, score, cost;

  /// Leaderboard percentages are k/14, so this gives the task count back.
  int get reliableTasks => (passAll * taskCount / 100).round();
  int get passedOnceTasks => (passOnce * taskCount / 100).round();
  double? get costPerReliableTask =>
      reliableTasks == 0 ? null : cost / reliableTasks;
  String get name => '$model ($effort)';
}

void main() {
  final rows = File('leaderboard.csv').readAsLinesSync().skip(1);
  final setups = [
    for (final r in rows.map((l) => l.split(',')))
      Setup(r[0], r[1], r[2], double.parse(r[3]), double.parse(r[4]),
          double.parse(r[5]), double.parse(r[7])),
  ];

  // Most reliable first, cheapest first among equals.
  setups.sort((a, b) => a.reliableTasks != b.reliableTasks
      ? b.reliableTasks.compareTo(a.reliableTasks)
      : a.cost.compareTo(b.cost));

  print('${'setup'.padRight(28)}every time   run cost');
  for (final s in setups) {
    print('${s.name.padRight(28)}'
        '${'${s.reliableTasks}/14'.padLeft(7)}   '
        '${'\$${s.cost.toStringAsFixed(2)}'.padLeft(10)}');
  }

  final best = setups.first.reliableTasks;
  final atBest = setups.where((s) => s.reliableTasks == best).length;
  print('\nMost tasks passed every time: $best of $taskCount, '
      'reached by $atBest setups.');

  final tasks = File('tasks.csv').readAsLinesSync().skip(1).map((l) {
    final i = l.lastIndexOf(','), j = l.lastIndexOf(',', i - 1);
    return (l.substring(0, j).replaceAll('"', ''), int.parse(l.substring(j + 1, i)));
  }).toList();
  final zero = tasks.where((t) => t.$2 == 0).length;
  print('Tasks with no passing run at all: $zero of ${tasks.length}.');
}
