import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// full  = Image.asset as-is
/// cache = cacheWidth = tile width x devicePixelRatio
/// nodpr = cacheWidth = tile width (forgot devicePixelRatio)
/// both  = cacheWidth and cacheHeight both set to the square tile
/// height = only cacheHeight = tile x devicePixelRatio (landscape photos in square, cover-fit tiles)
const mode = String.fromEnvironment('MODE', defaultValue: 'full');
const photoCount = 24;
const _memory = MethodChannel('photo_lab/memory');
final started = Stopwatch()..start();
final _logFile = File('${Directory.systemTemp.path}/v18.log');

/// Prints and appends to tmp/v18.log, so a release build on a device can be read back.
void log(String line) {
  debugPrint(line);
  _logFile.writeAsStringSync('$line\n', mode: FileMode.append);
}

void main() {
  if (_logFile.existsSync()) _logFile.deleteSync();
  runApp(const PhotoLab());
}

class PhotoLab extends StatelessWidget {
  const PhotoLab({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Photos ($mode)')),
        body: const PhotoGrid(),
      ),
    );
  }
}

class PhotoGrid extends StatefulWidget {
  const PhotoGrid({super.key});

  @override
  State<PhotoGrid> createState() => _PhotoGridState();
}

class _PhotoGridState extends State<PhotoGrid> {
  final _scroll = ScrollController();
  final _shown = <int>{};
  final _rasterMs = <double>[];
  final _buildMs = <double>[];
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _logMemory());
    _run();
  }

  Future<void> _run() async {
    await Future<void>.delayed(const Duration(seconds: 8));
    await _logMemory(tag: 'first-screen');
    _rasterMs.clear();
    _buildMs.clear();
    await _scroll.animateTo(_scroll.position.maxScrollExtent,
        duration: const Duration(seconds: 4), curve: Curves.linear);
    _logFrames('scroll-down');
    await Future<void>.delayed(const Duration(seconds: 6));
    await _logMemory(tag: 'bottom');
    _rasterMs.clear();
    _buildMs.clear();
    await _scroll.animateTo(0,
        duration: const Duration(seconds: 4), curve: Curves.linear);
    _logFrames('scroll-up');
    await Future<void>.delayed(const Duration(seconds: 6));
    await _logMemory(tag: 'top-again');
    log('V18DONE');
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final t in timings) {
      _rasterMs.add(t.rasterDuration.inMicroseconds / 1000);
      _buildMs.add(t.buildDuration.inMicroseconds / 1000);
    }
  }

  void _logFrames(String tag) {
    final over = _rasterMs.where((ms) => ms > 16.7).length;
    final worst = _rasterMs.isEmpty ? 0 : _rasterMs.reduce((a, b) => a > b ? a : b);
    final worstBuild = _buildMs.isEmpty ? 0 : _buildMs.reduce((a, b) => a > b ? a : b);
    log('V18FRAMES $mode $tag frames=${_rasterMs.length} rasterOver16ms=$over '
        'worstRasterMs=${worst.toStringAsFixed(1)} worstBuildMs=${worstBuild.toStringAsFixed(1)}');
  }

  Future<void> _logMemory({String tag = 'tick'}) async {
    int footprint = -1;
    try {
      footprint = await _memory.invokeMethod<int>('footprint') ?? -1;
    } on MissingPluginException {
      // Android: read dumpsys meminfo instead.
    }
    final cache = PaintingBinding.instance.imageCache;
    final mb = (int b) => (b / 1024 / 1024).toStringAsFixed(1);
    log('V18MEM $mode $tag t=${started.elapsedMilliseconds}ms '
        'cacheBytes=${mb(cache.currentSizeBytes)}MB cacheImages=${cache.currentSize} '
        'liveImages=${cache.liveImageCount} rss=${mb(ProcessInfo.currentRss)}MB '
        'maxRss=${mb(ProcessInfo.maxRss)}MB footprint=${mb(footprint)}MB shown=${_shown.length}');
  }

  @override
  void dispose() {
    _ticker?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const columns = 3;
      final tile = constraints.maxWidth / columns;
      final dpr = MediaQuery.devicePixelRatioOf(context);
      return GridView.builder(
        controller: _scroll,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns),
        itemCount: photoCount,
        itemBuilder: (context, i) => _photo(i, tile, dpr),
      );
    });
  }

  Widget _photo(int i, double tile, double dpr) {
    final path = 'assets/photos/photo_${i.toString().padLeft(2, '0')}.jpg';
    return Image.asset(
      path,
      fit: BoxFit.cover,
      cacheWidth: switch (mode) {
        'cache' => (tile * dpr).round(),
        'nodpr' => tile.round(),
        'both' => (tile * dpr).round(),
        _ => null,
      },
      cacheHeight: mode == 'both' || mode == 'height' ? (tile * dpr).round() : null,
      frameBuilder: (context, child, frame, sync) {
        if (frame != null && _shown.add(i)) {
          log('V18SHOWN $mode photo_$i t=${started.elapsedMilliseconds}ms');
        }
        return child;
      },
    );
  }
}
