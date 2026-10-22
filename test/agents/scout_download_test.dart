import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart'
    show PermissionHandlerPlatform;
import 'package:second_careers/components/professional/agents/scout_result_chips.dart';
import 'package:second_careers/models/professional/scout_job.dart';
import 'package:second_careers/services/common/android_sdk.dart';
import 'package:second_careers/services/common/download_service.dart';
import 'package:second_careers/utils/scout_download.dart';

import '../support/fake_downloads.dart';
import '../support/fake_permissions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => androidSdkOverride = null);

  late FakeDownloadStorage storage;
  late FakeDownloadNotifier notifier;
  late DownloadService service;
  final jobs = [
    ScoutJob.fromJson({'id': 1, 'job_title': 'Engineer'}),
  ];

  setUp(() {
    androidSdkOverride = () async => 34;
    PermissionHandlerPlatform.instance = FakePermissionPlatform(
      PermissionStatus.granted,
    );
    storage = FakeDownloadStorage();
    notifier = FakeDownloadNotifier();
    service = DownloadService(storage: storage, notifier: notifier);
  });

  /// Host with the real chip: tapping Download runs the scout flow.
  Future<void> pumpChips(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _ChipHost(jobs: jobs, service: service),
        ),
      ),
    );
  }

  testWidgets('Download saves to Downloads, notifies and offers Open', (
    tester,
  ) async {
    await pumpChips(tester);
    expect(find.text('Download'), findsOneWidget);
    await tester.tap(find.text('Download'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(storage.files.keys, [kScoutLiveFileName]);
    expect(notifier.calls.first, 'progress:$kScoutLiveFileName');
    expect(
      find.text('Saved to Downloads · $kScoutLiveFileName'),
      findsOneWidget,
    );
    expect(find.text('Download'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(storage.opened, ['content://downloads/$kScoutLiveFileName']);
  });

  testWidgets('no app for Excel files shows a toast with Share', (
    tester,
  ) async {
    storage.opens = false;
    await pumpChips(tester);
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('No app to open this file'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('a failed save shows the error toast and no snackbar action', (
    tester,
  ) async {
    storage.failWith = const DownloadException('disk full');
    await pumpChips(tester);
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not create the Excel file. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Open'), findsNothing);
    expect(notifier.calls.last, 'failed:$kScoutLiveFileName');
  });
}

class _ChipHost extends StatefulWidget {
  const _ChipHost({required this.jobs, required this.service});

  final List<ScoutJob> jobs;
  final DownloadService service;

  @override
  State<_ChipHost> createState() => _ChipHostState();
}

class _ChipHostState extends State<_ChipHost> {
  bool _busy = false;

  Future<void> _handleDownload() async {
    setState(() => _busy = true);
    await downloadScoutJobs(
      context,
      jobs: widget.jobs,
      fileName: kScoutLiveFileName,
      omit: kScoutLiveOmit,
      service: widget.service,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => ScoutResultChips(
    bestCount: 0,
    otherCount: 0,
    showFilters: false,
    selectedType: '',
    onSelectType: (_) {},
    isDownloading: _busy,
    onDownload: _handleDownload,
  );
}
