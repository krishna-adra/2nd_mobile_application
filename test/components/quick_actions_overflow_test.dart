import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/home/quick_action_tiles.dart';
import 'package:second_careers/components/professional/home/quick_actions.dart';

const _widths = [320.0, 375.0, 430.0];
const _scales = [1.0, 1.6];

Future<void> _pump(WidgetTester tester, double width, double scale) async {
  tester.view.physicalSize = Size(width, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 1200), textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: QuickActions(openRoles: 12, onJobs: () {}, onLearn: () {}, onCommunity: () {}, onAgents: () {}),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Size _tile(WidgetTester tester, String title) =>
    tester.getSize(find.ancestor(of: find.text(title), matching: find.byType(SmallTile)));

void main() {
  for (final width in _widths) {
    for (final scale in _scales) {
      testWidgets('Learning and Community tiles match and never overflow at ${width}dp x$scale text', (tester) async {
        await _pump(tester, width, scale);
        expect(tester.takeException(), isNull);
        expect(_tile(tester, 'Community'), _tile(tester, 'Learning'));
      });
    }
  }
}
