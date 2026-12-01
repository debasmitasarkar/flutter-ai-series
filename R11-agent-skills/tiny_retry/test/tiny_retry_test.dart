import 'package:test/test.dart';
import 'package:tiny_retry/tiny_retry.dart';

void main() {
  test('retries until success', () async {
    var n = 0;
    final r = await retry(() async {
      if (++n < 3) throw StateError('busy');
      return 'ok';
    }, base: Duration.zero);
    expect(r, 'ok');
    expect(n, 3);
  });
}
