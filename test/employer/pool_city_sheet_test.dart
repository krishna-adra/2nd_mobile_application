import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/employer/pool/pool_city_sheet.dart';
import 'package:second_careers/models/common/place_pick.dart';
import 'package:second_careers/models/employer/pool_filters.dart';
import 'package:second_careers/services/common/places_service.dart';

class _FakePlaces extends PlacesService {
  _FakePlaces() : super(apiKey: '');

  String? lastCountry;

  @override
  Future<List<PlaceSuggestion>> autocomplete(String query, {String? countryCode}) async {
    lastCountry = countryCode;
    return const [PlaceSuggestion(placeId: 'p1', primaryText: 'Pune', secondaryText: 'Maharashtra, India', fullText: 'Pune, Maharashtra, India')];
  }

  @override
  Future<PlacePick> details(PlaceSuggestion suggestion) async => const PlacePick(city: 'Pune', country: 'India', description: 'Pune, Maharashtra, India');
}

void main() {
  testWidgets('a picked place comes back as "City, Country" and is sent the way the web sends it', (tester) async {
    final places = _FakePlaces();
    List<String>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await PoolCitySheet.show(context, initial: const ['Mumbai, India'], countryCode: 'in', service: places),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Mumbai, India'), findsOneWidget);

    await tester.tap(find.text('Select your city'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Pun');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(places.lastCountry, 'in');
    await tester.tap(find.text('Pune'));
    await tester.pumpAndSettle();
    expect(find.text('Pune, India'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(result, ['Mumbai, India', 'Pune, India']);
    expect(PoolFilters(cities: result!).toRequest(searchText: '', page: 1)['location'], ['Mumbai&&&&&India', 'Pune&&&&&India']);
  });

  testWidgets('a chip removes its city', (tester) async {
    List<String>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await PoolCitySheet.show(context, initial: const ['Mumbai, India', 'Pune, India'], service: _FakePlaces()),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mumbai, India'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(result, ['Pune, India']);
  });
}
