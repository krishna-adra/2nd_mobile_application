import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/jobs/job_logo_tile.dart';

void main() {
  testWidgets('shows initials when the job has no logo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: JobLogoTile(initials: 'ZE', seed: 1)));
    expect(find.text('ZE'), findsOneWidget);
  });
}
