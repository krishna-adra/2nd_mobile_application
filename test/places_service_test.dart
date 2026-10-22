import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/services/common/places_service.dart';

const String _kTestKey = 'test-key';
const String _kReferer = 'https://web.example.com/';

http.Response _json(Object body) => http.Response(jsonEncode(body), 200);

void main() {
  group('PlacesService REST', () {
    test('autocomplete then details maps to a PlacePick', () async {
      final seen = <http.Request>[];
      final client = MockClient((req) async {
        seen.add(req);
        if (req.url.path.endsWith('autocomplete/json')) {
          return _json({
            'status': 'OK',
            'predictions': [
              {
                'place_id': 'p1',
                'description': 'Chennai, Tamil Nadu, India',
                'structured_formatting': {'main_text': 'Chennai', 'secondary_text': 'Tamil Nadu, India'},
              },
            ],
          });
        }
        return _json({
          'status': 'OK',
          'result': {
            'address_components': [
              {'long_name': 'Chennai', 'types': ['locality', 'political']},
              {'long_name': 'India', 'types': ['country', 'political']},
            ],
          },
        });
      });
      final service = PlacesService(apiKey: _kTestKey, referer: _kReferer, client: client);
      final list = await service.autocomplete('Chen', countryCode: 'IN');
      expect(list.single.primaryText, 'Chennai');
      expect(list.single.secondaryText, 'Tamil Nadu, India');
      final pick = await service.details(list.single);
      expect(pick.city, 'Chennai');
      expect(pick.country, 'India');
      expect(seen.first.url.queryParameters['types'], '(cities)');
      expect(seen.first.url.queryParameters['components'], 'country:in');
      expect(seen.first.headers['Referer'], _kReferer);
      expect(seen.last.url.queryParameters['sessiontoken'], seen.first.url.queryParameters['sessiontoken']);
    });

    test('ZERO_RESULTS is an empty list', () async {
      final client = MockClient((_) async => _json({'status': 'ZERO_RESULTS', 'predictions': []}));
      final service = PlacesService(apiKey: _kTestKey, referer: '', client: client);
      expect(await service.autocomplete('zzzz'), isEmpty);
    });

    test('REQUEST_DENIED surfaces Google status and message', () async {
      final client = MockClient(
        (_) async => _json({'status': 'REQUEST_DENIED', 'error_message': 'API keys with referer restrictions cannot be used with this API.'}),
      );
      final service = PlacesService(apiKey: _kTestKey, referer: '', client: client);
      await expectLater(
        service.autocomplete('Chen'),
        throwsA(
          isA<PlacesException>().having(describePlacesError, 'text', contains('REQUEST_DENIED: API keys with referer')),
        ),
      );
    });

    test('no Referer header when none configured', () async {
      late http.Request seen;
      final client = MockClient((req) async {
        seen = req;
        return _json({'status': 'OK', 'predictions': []});
      });
      await PlacesService(apiKey: _kTestKey, referer: '', client: client).autocomplete('Chen');
      expect(seen.headers.containsKey('Referer'), isFalse);
    });
  });
}
