import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Duration kFrame = Duration(milliseconds: 16);
const double kSlowFrameMs = 8;
const int kTopTypes = 3;
const int kHeavyBuilds = 100;

/// What one scenario measured.
class PerfSample {
  PerfSample(this.name);

  final String name;
  int frames = 0;
  int builds = 0;
  int maxBuildsInFrame = 0;
  double maxFrameMs = 0;
  int slowFrames = 0;
  int heavyFrames = 0;
  final List<int> series = [];
  int elements = 0;
  int depth = 0;
  Map<String, int> topTypes = {};

  double get buildsPerFrame => frames == 0 ? 0 : builds / frames;

  String get row =>
      '| $name | $frames | $builds | ${buildsPerFrame.toStringAsFixed(1)} | $maxBuildsInFrame | '
      '${maxFrameMs.toStringAsFixed(1)} | $slowFrames | $heavyFrames | $elements | $depth | '
      '${topTypes.entries.map((e) => '${e.key} x${e.value}').join(', ')} |';
}

const String kReportHeader =
    '| Scenario | Frames | Builds | Builds/frame | Max builds in a frame | Max frame ms | Frames over 8ms | Frames over 100 builds | Elements | Depth | Most rebuilt |\n'
    '|---|---|---|---|---|---|---|---|---|---|---|';

/// Counts widget builds through [debugOnRebuildDirtyWidget] and times pumps.
class PerfMeter {
  PerfMeter(this.tester);

  final WidgetTester tester;
  final List<PerfSample> samples = [];
  PerfSample? _current;
  final Map<String, int> _types = {};

  /// Builds of widgets of runtime type [type] since the last [begin].
  int buildsOf(String type) => _types[type] ?? 0;

  /// All counts since the last [begin].
  Map<String, int> get typeCounts => _types;
  int _frameBuilds = 0;

  void begin(String name) {
    _current = PerfSample(name);
    _types.clear();
    debugOnRebuildDirtyWidget = (element, _) {
      _current!.builds++;
      _frameBuilds++;
      _types.update(
        '${element.widget.runtimeType}',
        (v) => v + 1,
        ifAbsent: () => 1,
      );
    };
  }

  /// One timed frame.
  Future<void> frame([Duration step = kFrame]) async {
    _frameBuilds = 0;
    final watch = Stopwatch()..start();
    await tester.pump(step);
    watch.stop();
    final s = _current!;
    final ms = watch.elapsedMicroseconds / 1000;
    s.frames++;
    s.series.add(_frameBuilds);
    if (_frameBuilds > kHeavyBuilds) s.heavyFrames++;
    if (_frameBuilds > s.maxBuildsInFrame) s.maxBuildsInFrame = _frameBuilds;
    if (ms > s.maxFrameMs) s.maxFrameMs = ms;
    if (ms > kSlowFrameMs) s.slowFrames++;
  }

  Future<void> frames(int count) async {
    for (var i = 0; i < count; i++) {
      await frame();
    }
  }

  /// Drags [finder] up by [steps] x [dy], one frame per step.
  Future<void> scroll(Finder finder, {int steps = 30, double dy = 60}) async {
    final gesture = await tester.startGesture(tester.getCenter(finder));
    for (var i = 0; i < steps; i++) {
      await gesture.moveBy(Offset(0, -dy));
      await frame();
    }
    await gesture.up();
    await frames(10);
  }

  PerfSample end() {
    debugOnRebuildDirtyWidget = null;
    final s = _current!;
    final sorted = _types.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    s.topTypes = {for (final e in sorted.take(kTopTypes)) e.key: e.value};
    var count = 0;
    var deepest = 0;
    void visit(Element e, int d) {
      count++;
      if (d > deepest) deepest = d;
      e.visitChildren((c) => visit(c, d + 1));
    }

    visit(tester.binding.rootElement!, 0);
    s.elements = count;
    s.depth = deepest;
    samples.add(s);
    if (Platform.environment['PERF_VERBOSE'] != null) {
      // ignore: avoid_print
      print('${s.name}: ${s.series.join(',')}');
    }
    _current = null;
    return s;
  }

  /// Writes [samples] as a markdown table to [path] (when set).
  static void write(
    String? path,
    String title,
    List<PerfSample> samples, {
    Map<String, int> requests = const {},
  }) {
    if (path == null || path.isEmpty) return;
    final file = File(path)..createSync(recursive: true);
    final total = requests.values.fold(0, (a, b) => a + b);
    final calls = requests.entries
        .map((e) => '${e.key} x${e.value}')
        .join(', ');
    final rows = samples.map((s) => s.row).join('\n');
    file.writeAsStringSync(
      '# $title\n\n$kReportHeader\n$rows\n\nRequests: $total total. $calls\n',
    );
  }
}
