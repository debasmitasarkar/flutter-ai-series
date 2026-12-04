import 'dart:io';

// A plain dart:io HTTPS server, like the proxy that keeps an AI key off the phone.
Future<void> main() async {
  final ctx = SecurityContext()
    ..useCertificateChain('cert.pem')
    ..usePrivateKey('key.pem');
  final server = await HttpServer.bindSecure('127.0.0.1', 8443, ctx);
  print('listening ${Platform.version.split(' ').first}');
  await for (final req in server) {
    req.response.write('ok');
    await req.response.close();
  }
}
