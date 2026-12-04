import 'package:material_ui/material_ui.dart';

import 'clients.dart';
import 'clients_io.dart' if (dart.library.js_interop) 'clients_web.dart';

/// Cloudflare's post-quantum test host. Its trace page reports the TLS key
/// exchange it negotiated with *this* client in the `kex=` line.
final traceUrl = Uri.parse('https://pq.cloudflareresearch.com/cdn-cgi/trace');

void main() => runApp(const MaterialApp(home: PqCheckPage()));

class PqCheckPage extends StatefulWidget {
  const PqCheckPage({super.key});

  @override
  State<PqCheckPage> createState() => _PqCheckPageState();
}

class _PqCheckPageState extends State<PqCheckPage> {
  final _results = <String, String>{};

  @override
  void initState() {
    super.initState();
    _runAll();
  }

  Future<void> _runAll() async {
    for (final stack in stacks()) {
      final result = await _check(stack);
      debugPrint('V23|${stack.label}|$result');
      setState(() => _results[stack.label] = result);
    }
  }

  Future<String> _check(HttpStack stack) async {
    final client = stack.create();
    try {
      final body = (await client.get(traceUrl)).body;
      final fields = {
        for (final line in body.split('\n'))
          if (line.contains('=')) line.split('=').first: line.split('=').last,
      };
      return 'kex=${fields['kex']} tls=${fields['tls']} http=${fields['http']}';
    } catch (e) {
      return 'error: $e';
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post-quantum TLS check')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final MapEntry(:key, :value) in _results.entries)
            ListTile(
              title: Text(key),
              subtitle: Text(value),
              leading: Icon(
                value.contains('MLKEM') ? Icons.verified_user : Icons.warning_amber,
                color: value.contains('MLKEM') ? Colors.green : Colors.orange,
              ),
            ),
        ],
      ),
    );
  }
}
