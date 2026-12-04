# V23: Does Your Flutter App Speak Post-Quantum TLS?

Article: https://medium.com/@debasmitasarkar.93 (link added on publish day)

- `pq_check/`: Flutter 3.50.1 app. Calls https://pq.cloudflareresearch.com/cdn-cgi/trace through
  dart:io (package:http's default client), cupertino_http (iOS/macOS), cronet_http (Android) and
  package:http's BrowserClient (web), and shows the `kex=` line Cloudflare reports.
  `X25519MLKEM768` = hybrid post-quantum key exchange, `X25519` = classic only.
  Platform folders are not in the repo: run `flutter create --platforms android,ios,macos,web .` inside
  `pq_check/`, then add `<uses-permission android:name="android.permission.INTERNET"/>` to
  android/app/src/main/AndroidManifest.xml (release builds need it) and
  `com.apple.security.network.client` = true to both macos/Runner/*.entitlements.
  Run a release build: `flutter run --release`. On iOS set your own signing team first.
- `old_flutter_check/main.dart`: the same check with dart:io only, for older Flutter versions
  (drop it into a fresh `flutter create` app with `http` added and the INTERNET permission).
- `server/server.dart`: a plain dart:io HTTPS server. Create a throwaway cert first:
  `openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -keyout key.pem -out cert.pem -days 2 -subj /CN=localhost`
  then `dart run server.dart` and check it with
  `openssl s_client -connect 127.0.0.1:8443 -groups X25519MLKEM768:X25519 -brief`.
- `logs/`: every result from the runs on 2026-12-04.

Check any API your app calls (OpenSSL 3.5 or newer):

    openssl s_client -connect api.example.com:443 -groups X25519MLKEM768:X25519 -brief </dev/null
