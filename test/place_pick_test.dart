import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/fields/location_field.dart';
import 'package:second_careers/models/common/place_pick.dart';
import 'package:second_careers/services/common/places_service.dart';

void main() {
  test('city is the first component, country the component typed country', () {
    final pick = PlacePick.fromComponents(
      description: 'Pune, Maharashtra, India',
      components: const [
        PlaceComponent(name: 'Pune', types: ['locality', 'political']),
        PlaceComponent(name: 'Maharashtra', types: ['administrative_area_level_1']),
        PlaceComponent(name: 'India', types: ['country', 'political']),
      ],
    );
    expect(pick.city, 'Pune');
    expect(pick.country, 'India');
    expect(pick.description, 'Pune, Maharashtra, India');
  });

  test('falls back to description when there are no components', () {
    final pick = PlacePick.fromComponents(description: 'Somewhere', components: const []);
    expect(pick.city, 'Somewhere');
    expect(pick.country, '');
  });

  testWidgets('field opens the search sheet and returns the pick', (tester) async {
    PlacePick? got;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: LocationField(label: 'City', service: _FakePlaces(), onSelected: (p) => got = p)),
    ));
    await tester.tap(find.text('Select location'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Del');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delhi'));
    await tester.pumpAndSettle();
    expect(got?.city, 'Delhi');
    expect(got?.country, 'India');
  });
}

class _FakePlaces extends PlacesService {
  static const _delhi = PlaceSuggestion(placeId: 'x', primaryText: 'Delhi', secondaryText: 'India', fullText: 'Delhi, India');

  @override
  Future<List<PlaceSuggestion>> autocomplete(String query, {String? countryCode}) async => const [_delhi];

  @override
  Future<PlacePick> details(PlaceSuggestion suggestion) async => const PlacePick(city: 'Delhi', country: 'India', description: 'Delhi, India');
}
