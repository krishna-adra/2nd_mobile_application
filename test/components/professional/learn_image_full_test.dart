import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/learn/article_card.dart';
import 'package:second_careers/components/professional/learn/on_demand_card.dart';
import 'package:second_careers/models/professional/learning_post.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

const _outDir = String.fromEnvironment('LEARN_IMG_OUT');
const _ratios = {'16x9': [320, 180], '4x3': [320, 240], '1x1': [240, 240], '9x16': [180, 320]};
final _bytes = <String, Uint8List>{};

Future<Uint8List> _png(int w, int h) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = const Color(0xFF3B82F6));
  c.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), 12), Paint()..color = const Color(0xFFEF4444));
  c.drawRect(Rect.fromLTWH(0, h - 12.0, w.toDouble(), 12), Paint()..color = const Color(0xFF22C55E));
  c.drawCircle(Offset(w / 2, h / 2), w / 4, Paint()..color = const Color(0xFFFFFFFF));
  final img = await rec.endRecording().toImage(w, h);
  return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

class _Overrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client();
}

class _Client implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request(url);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Request implements HttpClientRequest {
  _Request(this.url);
  final Uri url;
  @override
  final HttpHeaders headers = _Headers();
  @override
  Future<HttpClientResponse> close() async => _Response(_bytes[url.pathSegments.last]!);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Headers implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.data);
  final Uint8List data;
  @override
  int get statusCode => 200;
  @override
  int get contentLength => data.length;
  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData, {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream<List<int>>.value(data).listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

void main() {
  setUpAll(() => HttpOverrides.global = _Overrides());

  for (final entry in _ratios.entries) {
    for (final kind in ['on_demand', 'resource', 'perspective']) {
      testWidgets('$kind shows the whole ${entry.key} image', (tester) async {
        final w = entry.value[0], h = entry.value[1];
        final name = '${entry.key}.png';
        await tester.runAsync(() async => _bytes[name] = await _png(w, h));
        final url = 'https://img.test/$name';
        final key = GlobalKey();
        final card = kind == 'on_demand'
            ? OnDemandCard(post: LearningPost(id: 1, title: 'Video title', image: url, category: 'Career'), onTap: () {})
            : ArticleCard(
                title: 'Article title',
                summary: 'A short summary of the article.',
                image: url,
                meta: kind,
                actionLabel: 'Read more',
                onTap: () {},
              );
        tester.view.physicalSize = const Size(375, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: Center(child: RepaintBoundary(key: key, child: SizedBox(width: 343, child: card))),
            ),
          ),
        );
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        final box = tester.renderObject<RenderImage>(find.byType(RawImage).first);
        expect(box.image, isNotNull, reason: 'image decoded (not the fallback)');
        expect(box.image!.width, w);
        final size = box.size;
        const maxTall = 1 / 1.3;
        final boxRatio = w / h < maxTall ? maxTall : w / h;
        expect(size.width / size.height, closeTo(boxRatio, 0.02), reason: 'box follows the image up to the cap');
        final drawn = applyBoxFit(box.fit!, Size(w.toDouble(), h.toDouble()), size).destination;
        expect(drawn.width / drawn.height, closeTo(w / h, 0.02), reason: 'drawn ratio equals source ratio');
        expect(drawn.width, lessThanOrEqualTo(size.width + 0.5));
        expect(drawn.height, lessThanOrEqualTo(size.height + 0.5), reason: 'whole image inside the box');
        expect(size.height, lessThanOrEqualTo(343 * 1.3 + 0.5));
        expect(box.fit, BoxFit.contain);
        if (_outDir.isNotEmpty) {
          await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final img = await boundary.toImage(pixelRatio: 1);
            final data = await img.toByteData(format: ui.ImageByteFormat.png);
            await Directory(_outDir).create(recursive: true);
            await File('$_outDir/$kind-${entry.key}.png').writeAsBytes(data!.buffer.asUint8List());
          });
        }
      });
    }
  }
}
