# V18: One Photo Ate 48 MB of My Flutter App

Code for the Medium article "One Photo Ate 48 MB of My Flutter App".

- `app/lib/main.dart`: a 3-column `GridView` of 24 photos. `--dart-define=MODE=` picks how they are decoded: `full` (plain `Image.asset`), `cache` (`cacheWidth` = tile × devicePixelRatio), `nodpr` (`cacheWidth` = tile, pixel ratio forgotten), `both` (`cacheWidth` and `cacheHeight`), `height` (`cacheHeight` only). The app waits, scrolls down and up, and logs `imageCache` size, RSS, frame times and, on iOS, the memory footprint.
- `app/ios/Runner/AppDelegate.swift`: a small method channel that returns `phys_footprint` (the number in Xcode's memory gauge).
- `tools/make_photos.py`: generates the 24 test photos (4000×3000 JPEGs, 0.7 to 3.6 MB). They are not in the repo. Needs Pillow 10.1 or newer:
  `python3 tools/make_photos.py app/assets/photos`
- `tools/ios_mode.sh`: release build on an iPhone over the cable, runs one mode, pulls the log. `IOS_DEVICE=<id> tools/ios_mode.sh cache`
- `tools/run.sh`: the same on an Android emulator (build the APK with the mode first), with screenshots.
- `results/`: the logs from the runs in the article (iOS = iPhone 12 Pro Max, iOS 26.7, release). `RESULTS.md` has every number.
- `screens/`: Android 16 emulator screenshots, status bar cropped.

Built with Flutter 3.50.1.

Note: on the Android emulator, GPU memory lives on the host computer, so the app's own memory numbers there undercount. Measure on a real device.
