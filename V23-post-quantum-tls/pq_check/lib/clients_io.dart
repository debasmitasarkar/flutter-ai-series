import 'dart:io';

import 'package:cronet_http/cronet_http.dart';
import 'package:cupertino_http/cupertino_http.dart';
import 'package:http/io_client.dart';

import 'clients.dart';

List<HttpStack> stacks() => [
      HttpStack('package:http (dart:io HttpClient)', () => IOClient(HttpClient())),
      if (Platform.isIOS || Platform.isMacOS)
        HttpStack('cupertino_http (URLSession)', () => CupertinoClient.defaultSessionConfiguration()),
      if (Platform.isAndroid) HttpStack('cronet_http (Cronet)', () => CronetClient.defaultCronetEngine()),
    ];
