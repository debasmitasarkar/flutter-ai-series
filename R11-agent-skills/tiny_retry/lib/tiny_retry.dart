/// Retries an async call with full-jitter exponential backoff.
library;

import 'dart:math';

Future<T> retry<T>(
  Future<T> Function() call, {
  int maxAttempts = 4,
  Duration base = const Duration(milliseconds: 500),
  bool Function(Object error)? retryIf,
  Random? random,
}) async {
  final rnd = random ?? Random();
  for (var attempt = 1; ; attempt++) {
    try {
      return await call();
    } catch (e) {
      if (attempt >= maxAttempts || !(retryIf?.call(e) ?? true)) rethrow;
      final cap = base * pow(2, attempt - 1);
      await Future<void>.delayed(cap * rnd.nextDouble());
    }
  }
}
