import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart'
    show PermissionHandlerPlatform;
import 'package:second_careers/components/employer/applicants/document_viewer_screen.dart';
import 'package:second_careers/components/professional/learn/resources_section.dart';
import 'package:second_careers/models/professional/learning_resource.dart';
import 'package:second_careers/services/common/android_sdk.dart';
import 'package:second_careers/services/common/download_service.dart';
import 'package:second_careers/services/common/document_loader.dart';

import 'support/fake_downloads.dart';
import 'support/fake_permissions.dart';

const _api = 'api.example.com';

http.StreamedResponse _reply(
  int status, {
  List<List<int>> chunks = const [],
  Map<String, String> headers = const {},
  int? length,
}) => http.StreamedResponse(
  Stream.fromIterable(chunks.map(Uint8List.fromList)),
  status,
  contentLength: length,
  headers: headers,
);

DownloadFetcher _fetcher(
  Future<http.StreamedResponse> Function(http.BaseRequest r) handler,
  List<http.BaseRequest> seen,
) => DownloadFetcher(
  clientFactory: () => MockClient.streaming((request, _) {
    seen.add(request);
    return handler(request);
  }),
);

class _NoLoader implements DocumentLoader {
  @override
  Future<Uint8List> load(String url) async => Uint8List(1);
}

/// The http stream needs real async time; then the UI settles.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => androidSdkOverride = null);

  group('DownloadFetcher', () {
    test(
      'follows a 301, 302, 307 chain and keeps the token off other hosts',
      () async {
        final seen = <http.BaseRequest>[];
        final fetcher = _fetcher((r) async {
          switch (r.url.path) {
            case '/file':
              return _reply(
                301,
                headers: {'location': 'https://cdn.example.net/a'},
              );
            case '/a':
              return _reply(302, headers: {'location': '/b'});
            case '/b':
              return _reply(
                307,
                headers: {'location': 'https://cdn.example.net/c.pdf?sig=1'},
              );
            default:
              return _reply(
                200,
                chunks: [
                  [1, 2],
                  [3],
                ],
                headers: {'content-type': 'application/pdf'},
              );
          }
        }, seen);
        final file = await fetcher.fetch(
          Uri.https(_api, '/file'),
          headers: {'Authorization': 'Bearer t'},
          headersHost: _api,
        );
        expect(seen.length, 4);
        expect(seen.first.headers['Authorization'], 'Bearer t');
        expect(
          seen.skip(1).any((r) => r.headers.containsKey('Authorization')),
          isFalse,
        );
        expect(file.bytes, [1, 2, 3]);
        expect(file.name, 'c.pdf');
        expect(file.mime, 'application/pdf');
      },
    );

    test('a third-party host never gets the headers', () async {
      final seen = <http.BaseRequest>[];
      final fetcher = _fetcher(
        (r) async => _reply(
          200,
          chunks: [
            [1],
          ],
        ),
        seen,
      );
      await fetcher.fetch(
        Uri.https('cdn.example.net', '/x.bin'),
        headers: {'Authorization': 'Bearer t'},
        headersHost: _api,
      );
      expect(seen.single.headers.containsKey('Authorization'), isFalse);
    });

    test(
      'Content-Disposition names the file, then the URL, then a default',
      () {
        final url = Uri.https('x.org', '/path/raw');
        expect(
          resolveFileName(
            url: url,
            disposition: 'attachment; filename="My CV.pdf"',
          ),
          'My CV.pdf',
        );
        expect(
          resolveFileName(
            url: url,
            disposition: "attachment; filename*=UTF-8''r%C3%A9sum%C3%A9.pdf",
          ),
          'résumé.pdf',
        );
        expect(
          resolveFileName(url: Uri.https('x.org', '/a/b%20c.docx')),
          'b c.docx',
        );
        expect(
          resolveFileName(
            url: Uri.https('x.org', '/'),
            mime: 'application/pdf',
          ),
          'download.pdf',
        );
        expect(resolveFileName(url: url, mime: 'image/png'), 'raw.png');
        expect(
          resolveFileName(
            url: url,
            disposition: 'attachment; filename="../../etc/x.pdf"',
          ),
          isNot(contains('/')),
        );
      },
    );

    test('reports progress when the length is known', () async {
      final fetcher = _fetcher(
        (r) async => _reply(
          200,
          chunks: [
            [1, 2],
            [3, 4],
          ],
          length: 4,
        ),
        [],
      );
      final steps = <double?>[];
      await fetcher.fetch(Uri.https('x.org', '/f.bin'), onProgress: steps.add);
      expect(steps, [0, 0.5, 1]);
    });

    test('an unknown length reports null progress', () async {
      final fetcher = _fetcher(
        (r) async => _reply(
          200,
          chunks: [
            [1],
          ],
        ),
        [],
      );
      final steps = <double?>[];
      await fetcher.fetch(Uri.https('x.org', '/f.bin'), onProgress: steps.add);
      expect(steps, [null]);
    });

    test('HTTP errors, empty bodies and redirect loops fail', () async {
      Future<void> expectFails(http.StreamedResponse Function() make) =>
          expectLater(
            _fetcher((r) async => make(), []).fetch(Uri.https('x.org', '/f')),
            throwsA(isA<DownloadException>()),
          );
      await expectFails(() => _reply(404));
      await expectFails(() => _reply(200));
      await expectFails(() => _reply(302, headers: {'location': '/f'}));
    });

    test('no network is a friendly failure', () async {
      final fetcher = DownloadFetcher(
        clientFactory: () =>
            MockClient((_) async => throw http.ClientException('offline')),
      );
      await expectLater(
        fetcher.fetch(Uri.https('x.org', '/f')),
        throwsA(
          isA<DownloadException>().having(
            (e) => e.message,
            'message',
            'No internet connection',
          ),
        ),
      );
    });
  });

  group('call sites', () {
    late FakeDownloadStorage storage;
    late FakeDownloadNotifier notifier;
    late List<http.BaseRequest> seen;
    var failing = false;

    setUp(() {
      androidSdkOverride = () async => 34;
      PermissionHandlerPlatform.instance = FakePermissionPlatform(
        PermissionStatus.granted,
      );
      storage = FakeDownloadStorage();
      notifier = FakeDownloadNotifier();
      seen = [];
      failing = false;
      DownloadService.instance = DownloadService(
        storage: storage,
        notifier: notifier,
        apiHost: _api,
        fetcher: _fetcher(
          (r) async => failing
              ? _reply(500)
              : _reply(
                  200,
                  chunks: [
                    [1, 2, 3, 4],
                  ],
                  length: 4,
                  headers: {'content-type': 'application/pdf'},
                ),
          seen,
        ),
      );
    });

    Future<void> pump(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );
    }

    testWidgets(
      'resources: a PDF card downloads in the app with a determinate notification',
      (tester) async {
        const resource = LearningResource(
          id: 1,
          title: 'Guide',
          attachedFile: 'files/guide.pdf',
        );
        await pump(tester, const ResourcesSection(resources: [resource]));
        await tester.tap(find.text('Download'));
        await tester.pumpAndSettle();
        await settle(tester);
      expect(seen.single.url.path, endsWith('files/guide.pdf'));
        expect(storage.files.keys, ['guide.pdf']);
        expect(
          notifier.calls.any((c) => c == 'progress:guide.pdf:100'),
          isTrue,
        );
        expect(notifier.calls.last, startsWith('complete:guide.pdf'));
        expect(find.text('Saved to Downloads · guide.pdf'), findsOneWidget);
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(storage.opened, ['content://downloads/guide.pdf']);
      },
    );

    testWidgets(
      'document viewer: the app bar downloads; a failure offers Retry that works',
      (tester) async {
        await pump(
          tester,
          SizedBox(
            height: 600,
            child: DocumentViewerScreen(
              title: 'Resume',
              url: 'https://cdn.example.org/professional/resume/cv.pdf',
              loader: _NoLoader(),
              pdfBuilder: (_, _, _) => const Text('pdf'),
            ),
          ),
        );
        await settle(tester);
        failing = true;
        await tester.tap(find.bySemanticsLabel('Download Resume'));
        await settle(tester);
        expect(
          find.textContaining('Could not download the file'),
          findsOneWidget,
        );
        expect(find.text('Open in browser'), findsWidgets);
        expect(notifier.calls.last, 'failed:cv.pdf');
        failing = false;
        await tester.tap(find.text('Retry'));
        await settle(tester);
        expect(storage.files.keys, ['cv.pdf']);
        expect(find.text('Saved to Downloads · cv.pdf'), findsOneWidget);
      },
    );
  });
}
