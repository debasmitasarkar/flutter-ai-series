import 'package:http/http.dart' as http;

/// One HTTP stack to test: a label and a factory for its package:http Client.
class HttpStack {
  const HttpStack(this.label, this.create);
  final String label;
  final http.Client Function() create;
}
