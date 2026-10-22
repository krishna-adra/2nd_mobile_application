import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/jobs/job_filter_chips_row.dart';
import 'package:second_careers/components/professional/jobs/job_filter_sheet.dart';
import 'package:second_careers/models/common/place_pick.dart';
import 'package:second_careers/models/professional/job_filters.dart';
import 'package:second_careers/models/professional/job_page.dart';
import 'package:second_careers/services/common/places_service.dart';
import 'package:second_careers/services/professional/jobs_service.dart';

import '../support/recording_client.dart';

class _FakePlaces extends PlacesService {
  _FakePlaces() : super(apiKey: '');

  final List<String?> countryCodes = [];

  @override
  Future<List<PlaceSuggestion>> autocomplete(
    String query, {
    String? countryCode,
  }) async {
    countryCodes.add(countryCode);
    return [
      PlaceSuggestion(
        placeId: 'x',
        primaryText: query,
        secondaryText: 'India',
        fullText: '$query, India',
      ),
    ];
  }

  @override
  Future<PlacePick> details(PlaceSuggestion s) async =>
      PlacePick(city: s.primaryText, country: 'India', description: s.fullText);
}

Future<void> _open(
  WidgetTester tester,
  JobFilters initial,
  _FakePlaces places,
  ValueChanged<JobFilters?> onResult,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => onResult(
            await JobFilterSheet.show(
              context,
              initial: initial,
              options: const JobFilterOptions(),
              workplaceOptions: const ['Remote'],
              countries: const ['India', 'All'],
              placesService: places,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _pickCity(WidgetTester tester, String query) async {
  await tester.tap(find.text('Search a city'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(ListTile).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'picking a city adds a chip, dedupes, removes and returns the list',
    (tester) async {
      JobFilters? result;
      final places = _FakePlaces();
      await _open(
        tester,
        const JobFilters(country: 'India'),
        places,
        (f) => result = f,
      );
      await _pickCity(tester, 'Pune');
      expect(find.text('Pune, India'), findsOneWidget);
      expect(places.countryCodes, everyElement('in'));
      await _pickCity(tester, 'Pune');
      expect(find.text('Pune, India'), findsOneWidget);
      await _pickCity(tester, 'Delhi');
      await tester.tap(find.text('Pune, India'));
      await tester.pumpAndSettle();
      expect(find.text('Pune, India'), findsNothing);
      await tester.tap(find.text('Show jobs'));
      await tester.pumpAndSettle();
      expect(result!.cities, ['Delhi, India']);
    },
  );

  testWidgets('Reset and Clear drop the city chips', (tester) async {
    JobFilters? result;
    final places = _FakePlaces();
    await _open(
      tester,
      const JobFilters(cities: ['Pune, India']),
      places,
      (f) => result = f,
    );
    expect(find.text('Pune, India'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Pune, India'), findsNothing);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(result!.cities, isEmpty);
  });

  testWidgets('the chips row shows city chips and removes one', (tester) async {
    JobFilters? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JobFilterChipsRow(
            filters: const JobFilters(cities: ['Pune, India']),
            onChanged: (f) => changed = f,
            onOpenFilters: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pune, India'));
    expect(changed!.cities, isEmpty);
  });

  test(
    'a city filter sends the web body: location objects plus cities',
    () async {
      final backend = RecordingBackend();
      final service = JobsService(backend.api);
      const filters = JobFilters(country: 'India', cities: ['Pune, India']);
      await service.search(filters: filters, text: '', page: 1);
      final json = backend.requests.single.json;
      expect(backend.requests.single.path, '/admin_jobs_meilisearch');
      expect(json['location'], [
        {'city': 'Pune', 'country': 'India'},
      ]);
      expect(json['cities'], ['Pune, India']);
      expect(json['country'], 'India');
      expect(json.containsKey('city'), isFalse);
    },
  );
}
