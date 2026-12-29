import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:second_careers/components/common/nav/app_version_label.dart';

PackageInfo _info(String version, String build) => PackageInfo(
  appName: 'Second Careers',
  packageName: 'com.secondcareers.second_careers',
  version: version,
  buildNumber: build,
);

Widget _host(Future<PackageInfo> Function() load) => MaterialApp(
  home: Scaffold(body: AppVersionLabel(load: load)),
);

void main() {
  test('formats the version with its build number', () {
    expect(AppVersionLabel.format(_info('1.0.1', '42')), 'Version 1.0.1 (42)');
  });

  test('leaves the build number out when it is empty', () {
    expect(AppVersionLabel.format(_info('1.0.1', '')), 'Version 1.0.1');
  });

  testWidgets('shows the installed version', (tester) async {
    await tester.pumpWidget(_host(() async => _info('1.2.3', '7')));
    await tester.pump();
    expect(find.text('Version 1.2.3 (7)'), findsOneWidget);
  });

  testWidgets('shows nothing when the version cannot be read', (tester) async {
    await tester.pumpWidget(_host(() async => throw Exception('no plugin')));
    await tester.pump();
    expect(find.byKey(const Key('app_version_label')), findsNothing);
  });
}
