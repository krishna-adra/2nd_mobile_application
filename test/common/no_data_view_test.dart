import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/layout/no_data_view.dart';
import 'package:second_careers/components/employer/applicants/applicants_empty_view.dart';
import 'package:second_careers/components/employer/applicants/best_fit_empty_view.dart';

const List<double> _widths = [320, 390, 430];
const double _kHeight = 700;

Future<void> _pump(WidgetTester tester, double width, Widget child, {double height = _kHeight}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

void main() {
  for (final width in _widths) {
    group('NoDataView at ${width.toInt()}dp', () {
      testWidgets('caps the illustration, centres it and never overflows', (tester) async {
        await _pump(tester, width, const NoDataView(message: 'Nothing here.', isScrollable: true));
        final image = tester.getRect(find.byType(Image));
        expect(image.width, lessThanOrEqualTo(kNoDataImageWidth));
        expect(image.center.dx, closeTo(width / 2, 0.5));
        expect(tester.getRect(find.text('No Data Found')).center.dx, closeTo(width / 2, 0.5));
        expect(image.center.dy, greaterThan(150), reason: 'centred in the space, not pinned to the top');
        expect(tester.takeException(), isNull);
      });

      testWidgets('scrolls instead of overflowing in a short space', (tester) async {
        await _pump(tester, width, BestFitEmptyView(onBrowsePool: () {}, onEditJob: () {}), height: 300);
        expect(tester.takeException(), isNull);
        expect(find.byType(CustomScrollView), findsOneWidget);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('sizes to its content inside a scroll view', (tester) async {
        await _pump(tester, width, SingleChildScrollView(child: ApplicantsEmptyView(message: 'None.', onBrowsePool: () {})));
        expect(tester.takeException(), isNull);
        expect(tester.getRect(find.byType(Image)).width, lessThanOrEqualTo(kNoDataImageWidth));
      });
    });
  }
}
