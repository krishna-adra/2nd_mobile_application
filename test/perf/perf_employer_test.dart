import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/employer/shell/employer_shell.dart';
import 'package:second_careers/models/common/user_role.dart';

import 'perf_app.dart';
import 'perf_fixtures.dart';
import 'perf_meter.dart';

const Duration _slow = Duration(milliseconds: 100);

void main() {
  setUpAll(loadFonts);

  testWidgets('employer app: heavy screens', (tester) async {
    final nav = await pumpApp(tester, UserRole.employer, const EmployerShell());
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

    Future<void> push(String route, String name) async {
      await measure('$name: open', () async {
        nav.currentState!.pushNamed(route);
        await loadFor(8);
      });
      await measure('$name: scroll', () => meter.scroll(visibleScroll()));
      nav.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    await measure('Employer Home (60 jobs): first load', () => loadFor(10));
    await measure('Employer Home: idle 30 frames', () => meter.frames(30));
    await measure(
      'Employer Home: scroll',
      () => meter.scroll(visibleScroll(), steps: 60),
    );

    await openTab('Applicants', 'Applicants (60): first open');
    await measure('Applicants: idle 30 frames', () => meter.frames(30));
    await measure(
      'Applicants: scroll',
      () => meter.scroll(visibleScroll(), steps: 60),
    );

    await openTab('Pool', 'Pool (60): first open');
    await measure('Pool: idle 30 frames', () => meter.frames(30));
    await measure(
      'Pool: scroll',
      () => meter.scroll(visibleScroll(), steps: 60),
    );
    await measure('Pool: type in search', () async {
      for (final text in ['a', 'ac', 'acc', 'acco']) {
        await tester.enterText(
          find.byType(EditableText).hitTestable().first,
          text,
        );
        await meter.frame();
      }
    });

    await openTab('Me', 'Employer profile: first open');
    await measure(
      'Employer profile: scroll',
      () => meter.scroll(visibleScroll()),
    );

    await openTab('Home', 'Tab switch: Me -> Home (revisit)');
    await openTab('Pool', 'Tab switch: Home -> Pool (revisit)');

    await push(EmployerRoutes.notifications, 'Employer notifications (60)');
    await push(EmployerRoutes.pricing, 'Employer pricing');

    PerfMeter.write(
      perfOut('employer.md'),
      'Employer app',
      meter.samples,
      requests: requestCounts,
    );
    await tester.pumpWidget(const SizedBox());
  }, timeout: const Timeout(Duration(minutes: 8)));
}
