import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/utils/external_link.dart';
import 'package:second_careers/utils/video_source.dart';
// The platform interface is part of the approved url_launcher package family.
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeLauncher extends UrlLauncherPlatform {
  _FakeLauncher({this.isLaunchable = true});

  final bool isLaunchable;

  @override
  LinkDelegate? get linkDelegate => null;
  final List<String> launched = [];

  @override
  Future<bool> canLaunch(String url) async => isLaunchable;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

Future<BuildContext> _pump(WidgetTester tester) async {
  late BuildContext captured;
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (context) {
    captured = context;
    return const SizedBox();
  }))));
  return captured;
}

void main() {
  group('parseExternalUrl', () {
    test('adds https to bare hosts', () => expect(parseExternalUrl('video.example.org/watch/1').toString(), 'https://video.example.org/watch/1'));
    test('keeps mailto and tel', () {
      expect(parseExternalUrl('mailto:a@b.com')?.scheme, 'mailto');
      expect(parseExternalUrl('tel:+911234')?.scheme, 'tel');
    });
    test('rejects empty and unsafe schemes', () {
      expect(parseExternalUrl('  '), isNull);
      expect(parseExternalUrl('javascript:alert(1)'), isNull);
      expect(parseExternalUrl('intent://x#Intent;end'), isNull);
      expect(parseExternalUrl('https://'), isNull);
    });
  });

  group('openUrl', () {
    testWidgets('launches a valid link', (tester) async {
      final fake = _FakeLauncher();
      UrlLauncherPlatform.instance = fake;
      final context = await _pump(tester);
      expect(await openUrl(context, 'https://2ndcareers.com/terms'), isTrue);
      expect(fake.launched, ['https://2ndcareers.com/terms']);
    });

    testWidgets('toasts when nothing can open the link', (tester) async {
      UrlLauncherPlatform.instance = _FakeLauncher(isLaunchable: false);
      final context = await _pump(tester);
      expect(await openUrl(context, 'https://2ndcareers.com', failureMessage: 'Nope'), isFalse);
      await tester.pump();
      expect(find.text('Nope'), findsOneWidget);
    });

    testWidgets('toasts for an empty link without launching', (tester) async {
      final fake = _FakeLauncher();
      UrlLauncherPlatform.instance = fake;
      final context = await _pump(tester);
      expect(await openUrl(context, ''), isFalse);
      expect(fake.launched, isEmpty);
    });

    testWidgets('openEmailApp builds a mailto link', (tester) async {
      final fake = _FakeLauncher();
      UrlLauncherPlatform.instance = fake;
      final context = await _pump(tester);
      await openEmailApp(context, to: 'info@2ndcareers.com', subject: 'Hi there');
      expect(fake.launched.single, 'mailto:info@2ndcareers.com?subject=Hi%20there');
    });
  });

  group('VideoSource.parse', () {
    test('youtube watch, short, embed and shorts links', () {
      for (final url in [
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        'https://youtu.be/dQw4w9WgXcQ',
        'https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1',
        'youtube.com/shorts/dQw4w9WgXcQ',
      ]) {
        final source = VideoSource.parse(url)!;
        expect(source.kind, VideoKind.youtube, reason: url);
        expect(source.id, 'dQw4w9WgXcQ', reason: url);
        expect(source.isPlayable, isTrue);
      }
    });
    test('vimeo is recognised but not playable in-app', () {
      final source = VideoSource.parse('https://vimeo.com/12345')!;
      expect(source.kind, VideoKind.vimeo);
      expect(source.isPlayable, isFalse);
    });
    test('direct files and streams play with video_player', () {
      expect(VideoSource.parse('https://cdn.example.org/a.mp4')!.kind, VideoKind.file);
      expect(VideoSource.parse('https://cdn.example.org/a.m3u8')!.isPlayable, isTrue);
    });
    test('a youtube link without an id is not playable', () => expect(VideoSource.parse('https://www.youtube.com/')!.isPlayable, isFalse));
    test('empty is null', () => expect(VideoSource.parse(''), isNull));
  });
}
