import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/app/professional/notifications/notification_tile.dart';
import 'package:second_careers/app/professional/shell/main_shell.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/store/professional/jobs_store.dart';

import 'perf_app.dart';
import 'perf_meter.dart';

const Duration _slow = Duration(milliseconds: 100);
const int _kMaxBuiltTiles = 25;
const int _kMaxBuildsInOneScrollFrame = 400;

void main() {
  setUpAll(loadFonts);

  Future<PerfMeter> openJobs(WidgetTester tester) async {
    await pumpApp(tester, UserRole.professional, const MainShell());
    final meter = PerfMeter(tester);
    for (var i = 0; i < 10; i++) {
      await tester.pump(_slow);
    }
    await tester.tap(find.text('Jobs').last);
    for (var i = 0; i < 8; i++) {
      await tester.pump(_slow);
    }
    return meter;
  }

  testWidgets('typing in the Jobs search box does not rebuild the job cards', (
    tester,
  ) async {
    final meter = await openJobs(tester);
    expect(find.byType(EditableText).hitTestable(), findsOneWidget);
    meter.begin('typing');
    for (final text in ['a', 'ac', 'acc']) {
      await tester.enterText(
        find.byType(EditableText).hitTestable().first,
        text,
      );
      await meter.frame();
    }
    meter.end();
    expect(meter.buildsOf('JobCard'), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('leaving the Jobs tab rebuilds neither Jobs nor Home', (
    tester,
  ) async {
    final meter = await openJobs(tester);
    meter.begin('Jobs -> Learn');
    await tester.tap(find.text('Learn').last);
    for (var i = 0; i < 8; i++) {
      await meter.frame(_slow);
    }
    meter.end();
    expect(meter.buildsOf('JobCard'), 0);
    expect(
      meter.buildsOf('HomeContent'),
      0,
      reason: 'Home is hidden and unchanged',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a change to the Jobs lists does not rebuild the hidden Profile tab',
    (tester) async {
      final meter = await openJobs(tester);
      await tester.tap(find.text('Me').last);
      for (var i = 0; i < 8; i++) {
        await tester.pump(_slow);
      }
      await tester.tap(find.text('Jobs').last);
      for (var i = 0; i < 8; i++) {
        await tester.pump(_slow);
      }
      final jobs = tester.element(find.byType(MainShell)).read<JobsStore>();
      meter.begin('jobs list change');
      jobs.removeRecommended(0);
      await meter.frame();
      meter.end();
      expect(meter.buildsOf('ProfileHeaderCard'), 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'scrolling Jobs and loading the next pages never rebuilds the whole list',
    (tester) async {
      final meter = await openJobs(tester);
      meter.begin('scroll');
      await meter.scroll(visibleScroll(), steps: 60);
      final sample = meter.end();
      expect(sample.maxBuildsInFrame, lessThan(_kMaxBuildsInOneScrollFrame));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a long notification list builds only the rows near the screen', (
    tester,
  ) async {
    final nav = await pumpApp(tester, UserRole.professional, const MainShell());
    nav.currentState!.pushNamed(AppRoutes.notifications);
    for (var i = 0; i < 10; i++) {
      await tester.pump(_slow);
    }
    final built = find
        .byType(NotificationTile, skipOffstage: false)
        .evaluate()
        .length;
    expect(built, greaterThan(0));
    expect(built, lessThan(_kMaxBuiltTiles));
    await tester.pumpWidget(const SizedBox());
  });
}
