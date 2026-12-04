import 'package:http/browser_client.dart';

import 'clients.dart';

List<HttpStack> stacks() => [HttpStack('package:http (browser fetch)', BrowserClient.new)];
