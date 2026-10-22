import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/home/quick_actions.dart';

const List<double> _widths = [320, 360, 390, 430];
const List<double> _scales = [1, 1.5, 2];

void main() {
  for (final width in _widths) {
    for (final scale in _scales) {
      testWidgets('bento has no overflow and equal small tiles at ${width}dp x$scale', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: Size(width, 900), textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: QuickActions(openRoles: 190, onJobs: () {}, onLearn: () {}, onCommunity: () {}, onAgents: () {}),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final learn = tester.getSize(find.ancestor(of: find.text('Learning'), matching: find.byType(InkWell)).first);
        final community = tester.getSize(find.ancestor(of: find.text('Community'), matching: find.byType(InkWell)).first);
        expect(community.height, learn.height);
      });
    }
  }
}
