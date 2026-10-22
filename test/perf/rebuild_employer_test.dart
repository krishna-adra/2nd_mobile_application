import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/employer/shell/employer_shell.dart';
import 'package:second_careers/components/employer/home/home_job_card.dart';
import 'package:second_careers/components/employer/notifications/employer_notification_tile.dart';
import 'package:second_careers/models/common/user_role.dart';

import 'perf_app.dart';
import 'perf_meter.dart';

const Duration _slow = Duration(milliseconds: 100);
const int _kMaxBuiltCards = 15;
const int _kMaxBuildsInOneScrollFrame = 300;

void main() {
  setUpAll(loadFonts);

  Future<GlobalKey<NavigatorState>> pumpShell(WidgetTester tester) async {
    final nav = await pumpApp(tester, UserRole.employer, const EmployerShell());
    for (var i = 0; i < 10; i++) {
      await tester.pump(_slow);
    }
    return nav;
  }

  testWidgets('Home with 60 job posts builds only the cards near the screen', (
    tester,
  ) async {
    await pumpShell(tester);
    final built = find
        .byType(HomeJobCard, skipOffstage: false)
        .evaluate()
        .length;
    expect(built, greaterThan(0));
    expect(built, lessThan(_kMaxBuiltCards));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a long notification list builds only the rows near the screen', (
    tester,
  ) async {
    final nav = await pumpShell(tester);
    nav.currentState!.pushNamed(EmployerRoutes.notifications);
    for (var i = 0; i < 10; i++) {
      await tester.pump(_slow);
    }
    final built = find
        .byType(EmployerNotificationTile, skipOffstage: false)
        .evaluate()
        .length;
    expect(built, greaterThan(0));
    expect(built, lessThan(_kMaxBuiltCards));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'scrolling the Pool and loading more pages never rebuilds the whole list',
    (tester) async {
      await pumpShell(tester);
      await tester.tap(find.text('Pool').last);
      for (var i = 0; i < 8; i++) {
        await tester.pump(_slow);
      }
      final meter = PerfMeter(tester)..begin('pool scroll');
      await meter.scroll(visibleScroll(), steps: 60);
      final sample = meter.end();
      expect(sample.maxBuildsInFrame, lessThan(_kMaxBuildsInOneScrollFrame));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
