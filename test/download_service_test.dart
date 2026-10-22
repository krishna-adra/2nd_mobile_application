import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart'
    show PermissionHandlerPlatform;
import 'package:second_careers/components/common/sheets/permission_copy.dart';
import 'package:second_careers/models/professional/scout_job.dart';
import 'package:second_careers/services/common/android_sdk.dart';
import 'package:second_careers/services/common/download_service.dart';
import 'package:second_careers/utils/scout_xlsx.dart';

import 'support/fake_downloads.dart';
import 'support/fake_permissions.dart';

const _mime = kScoutXlsxMime;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => androidSdkOverride = null);

  late FakeDownloadStorage storage;
  late FakeDownloadNotifier notifier;
  late DownloadService service;

  Future<BuildContext> pumpHost(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  FakePermissionPlatform setUpOs(
    PermissionStatus status, {
    int sdk = 34,
    PermissionStatus onRequest = PermissionStatus.granted,
  }) {
    androidSdkOverride = () async => sdk;
    storage = FakeDownloadStorage();
    notifier = FakeDownloadNotifier();
    service = DownloadService(storage: storage, notifier: notifier);
    final fake = FakePermissionPlatform(status, onRequest: onRequest);
    PermissionHandlerPlatform.instance = fake;
    return fake;
  }

  final bytes = Uint8List.fromList(List.generate(64, (i) => i));

  Future<DownloadResult?> run(BuildContext ctx, {String name = 'jobs.xlsx'}) =>
      service.download(ctx, bytes: bytes, name: name, mime: _mime);

  testWidgets('Android 10+ saves without a storage permission and notifies', (
    tester,
  ) async {
    final os = setUpOs(PermissionStatus.granted, sdk: 29);
    final ctx = await pumpHost(tester);
    final result = await run(ctx);
    expect(os.requests, 0);
    expect(result!.name, 'jobs.xlsx');
    expect(storage.files['jobs.xlsx'], bytes);
    expect(notifier.calls.length, 2);
    expect(notifier.calls.first, 'progress:jobs.xlsx');
    expect(notifier.calls.last, startsWith('complete:jobs.xlsx:'));
    expect(DownloadResult.parsePayload(result.toPayload())!.uri, result.uri);
  });

  testWidgets('Android 9 asks for storage first and never writes before', (
    tester,
  ) async {
    final os = setUpOs(PermissionStatus.denied, sdk: 28);
    final ctx = await pumpHost(tester);
    final pending = run(ctx);
    await tester.pumpAndSettle();
    expect(find.text(PermissionCopy.downloads.why), findsOneWidget);
    expect(storage.files, isEmpty);
    await tester.tap(find.text(PermissionCopy.downloads.allowLabel));
    await tester.pumpAndSettle();
    expect(os.requested.first, Permission.storage);
    expect(storage.files, isNotEmpty);
    expect((await pending)!.name, 'jobs.xlsx');
  });

  testWidgets('Android 9 refusal writes nothing and asks again next time', (
    tester,
  ) async {
    final os = setUpOs(PermissionStatus.denied, sdk: 28);
    final ctx = await pumpHost(tester);
    var pending = run(ctx);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(await pending, isNull);
    expect(storage.files, isEmpty);
    expect(notifier.calls, isEmpty);
    expect(os.requests, 0);

    pending = run(ctx);
    await tester.pumpAndSettle();
    expect(find.text(PermissionCopy.downloads.why), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(await pending, isNull);
  });

  testWidgets('declined notifications still complete the download', (
    tester,
  ) async {
    setUpOs(PermissionStatus.denied);
    final ctx = await pumpHost(tester);
    final pending = run(ctx);
    await tester.pumpAndSettle();
    expect(find.text(PermissionCopy.notification.title), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect((await pending)!.name, 'jobs.xlsx');
    expect(storage.files.keys, ['jobs.xlsx']);
    expect(notifier.calls, isEmpty);
  });

  testWidgets('a name already taken becomes name (1).xlsx', (tester) async {
    setUpOs(PermissionStatus.granted);
    final ctx = await pumpHost(tester);
    await run(ctx);
    final second = await run(ctx);
    final third = await run(ctx);
    expect(second!.name, 'jobs (1).xlsx');
    expect(third!.name, 'jobs (2).xlsx');
    expect(notifier.calls.last, contains('jobs (2).xlsx'));
  });

  testWidgets('a short write fails the download and notifies the failure', (
    tester,
  ) async {
    setUpOs(PermissionStatus.granted);
    storage.shortBy = 1;
    final ctx = await pumpHost(tester);
    await expectLater(run(ctx), throwsA(isA<DownloadException>()));
    expect(notifier.calls, ['progress:jobs.xlsx', 'failed:jobs.xlsx']);
  });

  testWidgets('a notification that cannot be posted does not fail the save', (
    tester,
  ) async {
    setUpOs(PermissionStatus.granted);
    notifier.failToPost = true;
    final ctx = await pumpHost(tester);
    expect((await run(ctx))!.name, 'jobs.xlsx');
  });

  test(
    'tapping a notification or cold starting from one opens the file',
    () async {
      storage = FakeDownloadStorage();
      const result = DownloadResult(
        uri: 'content://downloads/a.xlsx',
        name: 'a.xlsx',
        mime: _mime,
        size: 1,
      );
      notifier = FakeDownloadNotifier(launch: result.toPayload());
      service = DownloadService(storage: storage, notifier: notifier);
      notifier.tapHandler!(result.toPayload());
      await service.handleLaunchTap();
      expect(storage.opened, [result.uri, result.uri]);
      notifier.tapHandler!('not json');
      expect(storage.opened.length, 2);
    },
  );

  testWidgets('the saved workbook decodes back to the generated rows', (
    tester,
  ) async {
    setUpOs(PermissionStatus.granted);
    final ctx = await pumpHost(tester);
    final job = ScoutJob.fromJson({'id': 1, 'job_title': 'Engineer'});
    final book = buildScoutWorkbook(jobs: [job], fileName: 'x.xlsx')!;
    final data = Uint8List.fromList(book.bytes);
    final result = await service.download(
      ctx,
      bytes: data,
      name: book.name,
      mime: _mime,
    );
    expect(result!.size, data.length);
    final saved = storage.files[result.name]!;
    expect(saved.length, data.length);
    final rows = Excel.decodeBytes(saved)[kScoutSheetName].rows;
    expect(rows.length, 2);
    expect(rows[1].any((c) => c?.value.toString() == 'Engineer'), isTrue);
  });
}
