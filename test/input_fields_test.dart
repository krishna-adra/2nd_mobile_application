import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/fields/app_text_field.dart';
import 'package:second_careers/components/common/fields/location_field.dart';
import 'package:second_careers/components/professional/profile/profile_text_field.dart';
import 'package:second_careers/models/common/place_pick.dart';
import 'package:second_careers/services/common/places_service.dart';
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:second_careers/utils/input_formatters.dart';

Widget _host(Widget child) => MaterialApp(theme: AppTheme.light, home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)));

TextEditingValue _paste(TextInputFormatter f, String old, String pasted) =>
    f.formatEditUpdate(TextEditingValue(text: old), TextEditingValue(text: pasted, selection: TextSelection.collapsed(offset: pasted.length)));

void main() {
  group('formatters sanitise a paste instead of rejecting it', () {
    test('phone keeps digits and a leading plus', () {
      expect(_paste(const PhoneCharactersFormatter(), '', '+91 (987) 654-3210').text, '+919876543210');
      expect(_paste(const PhoneCharactersFormatter(), '', '98+76').text, '9876');
    });

    test('digits only strips separators and truncates', () {
      expect(_paste(const DigitsOnlyFormatter(maxLength: 10), '', '98765 43210').text, '9876543210');
      expect(_paste(const DigitsOnlyFormatter(maxLength: 10), '', '+91 98765 43210').text, '9876543210');
      expect(_paste(const DigitsOnlyFormatter(maxLength: 3), '', '12 years').text, '12');
    });

    test('truncating formatter cuts a long paste', () {
      expect(_paste(const TruncatingFormatter(5), '', 'abcdefgh').text, 'abcde');
    });
  });

  group('text fields', () {
    testWidgets('AppTextField accepts a pasted phone number', (tester) async {
      final c = TextEditingController();
      await tester.pumpWidget(_host(AppTextField(controller: c, label: 'Phone', hint: 'Phone', keyboardType: TextInputType.phone, inputFormatters: const [DigitsOnlyFormatter(maxLength: 10)])));
      await tester.enterText(find.byType(TextField), '98765 43210');
      expect(c.text, '9876543210');
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enableInteractiveSelection, isTrue);
      expect(field.readOnly, isFalse);
    });

    testWidgets('ProfileTextField truncates a long paste to maxLength', (tester) async {
      final c = TextEditingController();
      await tester.pumpWidget(_host(ProfileTextField(controller: c, label: 'About', maxLength: 5)));
      await tester.enterText(find.byType(TextField), 'abcdefghij');
      expect(c.text, 'abcde');
    });

    for (final name in ['AppTextField', 'ProfileTextField', 'LocationField']) {
      testWidgets('$name draws only the frame border (single outline)', (tester) async {
        final c = TextEditingController();
        final Widget field = switch (name) {
          'AppTextField' => AppTextField(controller: c, label: 'Name', hint: 'Name'),
          'ProfileTextField' => ProfileTextField(controller: c, label: 'Name'),
          _ => LocationField(label: 'City', onSelected: (_) {}, service: _NoKeyPlaces()),
        };
        await tester.pumpWidget(_host(field));
        if (name != 'LocationField') {
          await tester.tap(find.byType(TextField));
          await tester.pump();
          final decoration = tester.widget<TextField>(find.byType(TextField)).decoration!;
          for (final b in [decoration.border, decoration.enabledBorder, decoration.focusedBorder, decoration.disabledBorder, decoration.errorBorder, decoration.focusedErrorBorder]) {
            expect(b, InputBorder.none);
          }
          expect(decoration.filled, isFalse);
          expect(find.byType(InkWell), findsNothing);
          final frames = tester.widgetList<Container>(find.byType(Container)).where((w) => w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).border != null);
          final border = (frames.first.decoration! as BoxDecoration).border! as Border;
          expect(border.top.width, 1.5);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('location field', () {
    testWidgets('shows no developer text without a key', (tester) async {
      await tester.pumpWidget(_host(LocationField(label: 'City', onSelected: (_) {}, service: _NoKeyPlaces())));
      expect(find.textContaining('GOOGLE_PLACES_KEY'), findsNothing);
      await tester.tap(find.text('Select location'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Places:'), findsNothing);
      expect(find.textContaining('GOOGLE_PLACES_KEY'), findsNothing);
      expect(find.text('Powered by OpenStreetMap'), findsOneWidget);
    });

    testWidgets('sheet shows the real Places error message', (tester) async {
      await tester.pumpWidget(_host(LocationField(label: 'City', onSelected: (_) {}, service: _FailingPlaces())));
      await tester.tap(find.text('Select location'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Del');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.textContaining('REQUEST_DENIED: API key not authorized'), findsOneWidget);
    });

    test('describePlacesError reads platform messages', () {
      expect(describePlacesError(PlatformException(code: 'API_ERROR', message: 'API not enabled')), 'API not enabled');
      expect(describePlacesError(TimeoutException('x')), 'The search timed out.');
    });
  });
}

class _NoKeyPlaces extends PlacesService {
  _NoKeyPlaces() : super(apiKey: '');
}

class _FailingPlaces extends PlacesService {
  _FailingPlaces() : super(apiKey: '');

  @override
  Future<List<PlaceSuggestion>> autocomplete(String query, {String? countryCode}) async =>
      throw PlatformException(code: 'API_ERROR', message: 'REQUEST_DENIED: API key not authorized');

  @override
  Future<PlacePick> details(PlaceSuggestion suggestion) async => throw StateError('unused');
}
