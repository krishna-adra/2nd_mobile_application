import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/nav/account_drawer_frame.dart';
import 'package:second_careers/components/professional/nav/drawer_item.dart';
import 'package:second_careers/public/app_icons.dart';

const List<Size> _screens = [Size(320, 568), Size(360, 640), Size(412, 915)];
const List<double> _scales = [1, 1.5];

Widget _host(Size size, double scale) {
  return MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale), padding: const EdgeInsets.only(top: 24, bottom: 16)),
    child: MaterialApp(
      home: Scaffold(
        drawer: AccountDrawerFrame(
          initials: 'NL',
          name: 'Northwind Labs International Recruitment Partners',
          subtitle: 'Priya Nair · Owner · Hiring manager',
          badge: const Text('Premium plan'),
          items: [
            for (final label in ['My profile', 'Upgrade', 'Help', 'Get support']) DrawerItem(icon: AppIcons.person, label: label, onTap: () {}),
          ],
          footer: DrawerItem(icon: AppIcons.logout, label: 'Sign out', onTap: () {}),
        ),
        body: const SizedBox.shrink(),
      ),
    ),
  );
}

void main() {
  for (final size in _screens) {
    for (final scale in _scales) {
      testWidgets('drawer fits ${size.width.toInt()}x${size.height.toInt()} at text scale $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(size, scale));
        tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final drawer = tester.getRect(find.byType(Drawer));
        expect(drawer.width, lessThanOrEqualTo(size.width * 0.85 + 0.01));
        expect(drawer.width, lessThanOrEqualTo(312));
        final signOut = tester.getRect(find.text('Sign out'));
        expect(signOut.bottom, lessThanOrEqualTo(size.height));
        expect(tester.getRect(find.text('Sign out')).top, greaterThan(0));
        expect(tester.getSize(find.byType(DrawerItem).first).height, greaterThanOrEqualTo(52));
      });
    }
  }
}
