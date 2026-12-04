import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Same check as pq_check, dart:io only, for older Flutter versions.
void main() async {
  runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('checking…')))));
  final body = (await http.get(Uri.parse('https://pq.cloudflareresearch.com/cdn-cgi/trace'))).body;
  final kex = body.split('\n').firstWhere((l) => l.startsWith('kex='));
  debugPrint('V23old|dart:io|$kex');
}
