import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/app/professional/jobs/jobs_routes.dart';
import 'package:second_careers/app/professional/shell/main_shell.dart';
import 'package:second_careers/models/common/user_role.dart';

import 'perf_app.dart';
import 'perf_fixtures.dart';
import 'perf_meter.dart';

const Duration _slow = Duration(milliseconds: 100);

void main() {
  setUpAll(loadFonts);

  testWidgets('professional app: heavy screens', (tester) async {
    final nav = await pumpApp(tester, UserRole.professional, const MainShell());
    requestCounts.clear();
    final meter = PerfMeter(tester);

    Future<void> measure(String name, Future<void> Function() body) async {
      meter.begin(name);
      await body();
      meter.end();
    }

    Future<void> loadFor(int n) async {
      for (var i = 0; i < n; i++) {
        await meter.frame(_slow);
      }
    }

    Future<void> openTab(String label, String name) => measure(name, () async {
      await tester.tap(find.text(label).last);
      await loadFor(8);
    });

    Future<void> push(String route, String name, {Object? args}) async {
      await measure('$name: open', () async {
        nav.currentState!.pushNamed(route, arguments: args);
        await loadFor(8);
      });
      await measure('$name: scroll', () => meter.scroll(visibleScroll()));
      nav.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    await measure('Home: first load', () => loadFor(10));
    await measure('Home: idle 30 frames', () => meter.frames(30));
    await measure('Home: scroll', () => meter.scroll(visibleScroll()));

    await openTab('Jobs', 'Jobs: first open (60 cards)');
    await measure('Jobs: idle 30 frames', () => meter.frames(30));
    await measure(
      'Jobs: scroll',
      () => meter.scroll(visibleScroll(), steps: 60),
    );
    await measure('Jobs: type in search', () async {
      for (final text in ['a', 'ac', 'acc', 'acco']) {
        await tester.enterText(
          find.byType(EditableText).hitTestable().first,
          text,
        );
        await meter.frame();
      }
    });

    await openTab('Learn', 'Learn: first open');
    await measure('Learn: scroll', () => meter.scroll(visibleScroll()));

    await openTab('Me', 'Profile: first open');
    await measure('Profile: scroll', () => meter.scroll(visibleScroll()));

    await openTab('Home', 'Tab switch: Me -> Home (revisit)');
    await openTab('Jobs', 'Tab switch: Home -> Jobs (revisit)');

    await push(JobsRoutes.detail, 'Job detail', args: 9006);
    await push(AppRoutes.notifications, 'Notifications (60)');
    await push(AppRoutes.pricing, 'Pricing');

    PerfMeter.write(
      perfOut('professional.md'),
      'Professional app',
      meter.samples,
      requests: requestCounts,
    );
    await tester.pumpWidget(const SizedBox());
  }, timeout: const Timeout(Duration(minutes: 8)));
}
