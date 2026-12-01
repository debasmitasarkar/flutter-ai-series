import 'package:tiny_retry/tiny_retry.dart';

Future<void> main() async {
  var calls = 0;
  final answer = await retry(() async {
    if (++calls < 3) throw StateError('busy');
    return 'done after $calls calls';
  });
  print(answer);
}
