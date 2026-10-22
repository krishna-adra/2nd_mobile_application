import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/expandable_text.dart';

const String _long = 'This is a long description that keeps going and going so that it cannot fit in three lines of a narrow box. ' 
    'More words follow here to be sure it wraps many times over in the available width of the test surface.';

Widget _host(String text, {double width = 200}) => MaterialApp(
  home: Scaffold(
    body: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: ExpandableText(text))),
  ),
);

void main() {
  testWidgets('short text shows no toggle', (tester) async {
    await tester.pumpWidget(_host('Short text'));
    expect(find.text('Read more'), findsNothing);
  });

  testWidgets('long text collapses and toggles', (tester) async {
    await tester.pumpWidget(_host(_long));
    expect(find.text('Read more'), findsOneWidget);
    expect(tester.widget<Text>(find.text(_long)).maxLines, kDefaultCollapsedLines);

    await tester.tap(find.text('Read more'));
    await tester.pumpAndSettle();
    expect(find.text('Read less'), findsOneWidget);
    expect(tester.widget<Text>(find.text(_long)).maxLines, isNull);

    await tester.tap(find.text('Read less'));
    await tester.pumpAndSettle();
    expect(find.text('Read more'), findsOneWidget);
  });

  testWidgets('a few long lines still get the toggle (line count, not length)', (tester) async {
    await tester.pumpWidget(_host('a\nb\nc\nd\ne'));
    expect(find.text('Read more'), findsOneWidget);
  });

  testWidgets('html is flattened to plain text', (tester) async {
    await tester.pumpWidget(_host('<p>Hello &amp; welcome</p><ul><li>One</li></ul>', width: 400));
    expect(find.textContaining('Hello & welcome'), findsOneWidget);
    expect(find.textContaining('<p>'), findsNothing);
  });

  testWidgets('empty text renders nothing', (tester) async {
    await tester.pumpWidget(_host('   '));
    expect(find.byType(Text), findsNothing);
  });
}
