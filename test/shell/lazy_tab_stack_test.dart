import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/layout/lazy_tab_stack.dart';

int _builds = 0;

class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) {
    _builds++;
    return ListView.builder(itemCount: 200, itemBuilder: (_, i) => SizedBox(height: 50, child: Text('row $i')));
  }
}

/// Reads the nearest TickerMode above the probe without subscribing to it.
bool _tickersEnabled(WidgetTester tester) => tester
    .widget<TickerMode>(find.ancestor(of: find.byType(_Probe, skipOffstage: false), matching: find.byType(TickerMode, skipOffstage: false)).first)
    .enabled;

void main() {
  late ValueNotifier<int> index;
  late LazyTabsController tabs;

  Future<void> pumpStack(WidgetTester tester) async {
    _builds = 0;
    index = ValueNotifier(0);
    tabs = LazyTabsController(2);
    addTearDown(() {
      tabs.dispose();
      index.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: LazyTabStack(
          controller: tabs,
          listenable: index,
          currentIndex: () => index.value,
          tabs: const [_Probe(), Center(child: Text('second'))],
        ),
      ),
    );
  }

  double offset(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

  testWidgets('changing tab does not rebuild the tab body and stops its tickers', (tester) async {
    await pumpStack(tester);
    expect(_builds, 1);
    index.value = 1;
    await tester.pump();
    await tester.pump();
    expect(_builds, 1, reason: 'switching tabs must not rebuild the first tab body');
    expect(find.text('second'), findsOneWidget);
    expect(_tickersEnabled(tester), isFalse);
    index.value = 0;
    await tester.pump();
    expect(_builds, 1);
    expect(_tickersEnabled(tester), isTrue);
  });

  testWidgets('leaving a tab scrolls it back to the top', (tester) async {
    await pumpStack(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    expect(offset(tester), greaterThan(0));
    index.value = 1;
    await tester.pump();
    await tester.pump();
    index.value = 0;
    await tester.pump();
    expect(offset(tester), 0);
  });

  testWidgets('re-tapping the active tab scrolls to the top smoothly', (tester) async {
    await pumpStack(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    tabs.retap(0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(offset(tester), greaterThan(0), reason: 'still animating');
    await tester.pump(const Duration(milliseconds: 300));
    expect(offset(tester), 0);
  });

  testWidgets('a tab is built one frame after it is selected', (tester) async {
    await pumpStack(tester);
    index.value = 1;
    await tester.pump();
    expect(find.text('second', skipOffstage: false), findsNothing);
    await tester.pump();
    expect(find.text('second'), findsOneWidget);
  });
}
