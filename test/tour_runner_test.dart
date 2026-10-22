import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/tour/tour_keys.dart';
import 'package:second_careers/components/professional/tour/tour_runner.dart';
import 'package:second_careers/json/professional/tour_json.dart';

const _steps = [
  TourStep(order: 1, target: 'body', title: 'Welcome', content: 'First'),
  TourStep(order: 2, target: 'nav_jobs', title: 'Jobs', content: 'Second'),
];

Widget _app({
  required bool active,
  required VoidCallback onFinish,
  Widget? body,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Stack(
        children: [
          body ??
              Center(
                child: SizedBox(key: TourKeys.navJobs, width: 80, height: 40),
              ),
          TourRunner(steps: _steps, isActive: active, onFinish: onFinish),
        ],
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  testWidgets('walks the steps with Next, Back and Finish like the web', (
    tester,
  ) async {
    var finished = 0;
    await tester.pumpWidget(_app(active: true, onFinish: () => finished++));
    await _settle(tester);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Back'), findsNothing);

    await tester.tap(find.text('Next'));
    await _settle(tester);
    expect(find.text('Jobs'), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.tap(find.text('Back'));
    await _settle(tester);
    expect(find.text('Welcome'), findsOneWidget);
    expect(finished, 0);

    await tester.tap(find.text('Next'));
    await _settle(tester);
    await tester.tap(find.text('Finish'));
    await _settle(tester);
    expect(finished, 1);
    expect(find.text('Jobs'), findsNothing);
  });

  testWidgets('Skip ends the tour and calls onFinish once', (tester) async {
    var finished = 0;
    await tester.pumpWidget(_app(active: true, onFinish: () => finished++));
    await _settle(tester);
    await tester.tap(find.text('Skip'));
    await _settle(tester);
    expect(finished, 1);
    expect(find.text('Welcome'), findsNothing);
  });

  testWidgets('does nothing while inactive', (tester) async {
    await tester.pumpWidget(_app(active: false, onFinish: () {}));
    await _settle(tester);
    expect(find.text('Welcome'), findsNothing);
  });

  testWidgets('going inactive removes the tour without finishing it', (
    tester,
  ) async {
    var finished = 0;
    await tester.pumpWidget(_app(active: true, onFinish: () => finished++));
    await _settle(tester);
    await tester.pumpWidget(_app(active: false, onFinish: () => finished++));
    await _settle(tester);
    expect(find.text('Welcome'), findsNothing);
    expect(finished, 0);
  });

  testWidgets('scrolls an off-screen target into view before its step', (
    tester,
  ) async {
    final controller = ScrollController();
    final body = SingleChildScrollView(
      controller: controller,
      child: Column(
        children: [
          const SizedBox(height: 2000),
          SizedBox(key: TourKeys.navJobs, width: 80, height: 40),
          const SizedBox(height: 600),
        ],
      ),
    );
    await tester.pumpWidget(_app(active: true, onFinish: () {}, body: body));
    await _settle(tester);
    expect(controller.offset, 0);
    await tester.tap(find.text('Next'));
    await _settle(tester);
    expect(controller.offset, greaterThan(1000));
    final box = tester.getRect(find.byKey(TourKeys.navJobs));
    expect(box.top, greaterThan(0));
    expect(box.bottom, lessThan(tester.view.physicalSize.height));
  });
}
