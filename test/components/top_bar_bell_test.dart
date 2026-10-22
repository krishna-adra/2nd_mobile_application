import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:second_careers/components/common/nav/app_top_bar.dart';
import 'package:second_careers/components/common/nav/notification_bell.dart';

void main() {
  testWidgets('bell has a 48dp hit area and responds at its corner and badge', (tester) async {
    var bellTaps = 0;
    var avatarTaps = 0;
    tester.view.physicalSize = const Size(375, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppTopBar(initials: 'KK', notificationCount: 12, onAvatarTap: () => avatarTaps++, onBellTap: () => bellTaps++),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(NotificationBell));
    expect(rect.width, greaterThanOrEqualTo(48));
    expect(rect.height, greaterThanOrEqualTo(48));

    await tester.tapAt(rect.topLeft + const Offset(1, 1));
    await tester.tapAt(rect.bottomRight - const Offset(1, 1));
    expect(bellTaps, 2, reason: 'corners of the hit area');

    await tester.tapAt(tester.getCenter(find.text('9+')));
    expect(bellTaps, 3, reason: 'the badge must not swallow taps');
    expect(avatarTaps, 0);
  });

  testWidgets('bell without unread count is tappable and labelled', (tester) async {
    var bellTaps = 0;
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: Scaffold(body: NotificationBell(count: 0, onTap: () => bellTaps++))));
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    await tester.tap(find.byType(NotificationBell));
    expect(bellTaps, 1);
  });
}
