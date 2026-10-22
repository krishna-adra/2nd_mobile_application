import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../models/common/place_pick.dart';

const String _kAutocompleteUrl =
    'https://maps.googleapis.com/maps/api/place/autocomplete/json';
const String _kDetailsUrl =
    'https://maps.googleapis.com/maps/api/place/details/json';
const String _kAndroidPackage = 'com.secondcareers.second_careers';
const Duration _kTimeout = Duration(seconds: 10);
const int _kTokenLength = 24;
const String _kTokenChars = 'abcdefghijklmnopqrstuvwxyz0123456789';
final Random _random = Random.secure();

String _newSessionToken() => List.generate(
  _kTokenLength,
  (_) => _kTokenChars[_random.nextInt(_kTokenChars.length)],
).join();

const String _kPhotonUrl = 'https://photon.komoot.io/api/';
const int _kPhotonLimit = 6;
const Duration _kPhotonTimeout = Duration(seconds: 8);
const String _kPhotonPrefix = 'photon:';

/// A Google Places REST failure carrying Google's own status and message.
class PlacesException implements Exception {
  const PlacesException(this.status, [this.message = '']);

  final String status;
  final String message;

  @override
  String toString() => message.isEmpty ? status : '$status: $message';
}

/// Turns a Places failure into text for the sheet: Google's own status and
/// message for key / API / quota problems, a plain sentence for network failures.
String describePlacesError(Object error) {
  if (error is PlacesException) return error.toString();
  if (error is PlatformException) return (error.message ?? error.code).trim();
  if (error is TimeoutException) return 'The search timed out.';
  if (error is SocketException) return 'No internet connection.';
  if (error is http.ClientException) return error.message;
  return error
      .toString()
      .replaceFirst(RegExp(r'^[A-Za-z]*(Exception|Error): '), '')
      .trim();
}

/// Location autocomplete and details. With a Google key it calls the Places
/// REST API (legacy `place/autocomplete` + `place/details`, the web service the
/// web app's key is enabled for); otherwise it falls back to the free
/// OpenStreetMap-based Photon search. The key is `GOOGLE_PLACES_ANDROID_KEY`
/// when given, else the web key `GOOGLE_PLACES_KEY` (sent with the web origin as
/// `Referer` when `PLACES_REFERER` is set, for referrer-restricted keys). One
/// billing session token covers the autocomplete calls and the details call.
class PlacesService {
  PlacesService({
    String? apiKey,
    String? referer,
    String? language,
    http.Client? client,
  }) : _key =
           apiKey ??
           (AppConfig.googlePlacesAndroidKey.isNotEmpty
               ? AppConfig.googlePlacesAndroidKey
               : AppConfig.googlePlacesKey),
       _referer =
           referer ??
           (apiKey == null && AppConfig.googlePlacesAndroidKey.isNotEmpty
               ? ''
               : AppConfig.placesReferer),
       _language = language ?? 'en',
       _http = client;

  final String _key;
  final String _referer;
  final String _language;
  http.Client? _http;
  String _session = _newSessionToken();

  /// Autocomplete is always available (Google with a key, Photon without).
  bool get isEnabled => true;

  /// True when suggestions come from Google Places (a key was provided).
  bool get usesGoogle => _key.isNotEmpty;

  http.Client get _client => _http ??= http.Client();

  Map<String, String> get _headers {
    if (_referer.isNotEmpty) return {'Referer': _referer};
    if (AppConfig.googlePlacesAndroidKey.isNotEmpty && AppConfig.googlePlacesAndroidCert.isNotEmpty) {
      return {'X-Android-Package': _kAndroidPackage, 'X-Android-Cert': AppConfig.googlePlacesAndroidCert.toUpperCase()};
    }
    return const {};
  }

  /// Suggestions for [query]; [countryCode] is an optional ISO 3166-1 alpha-2
  /// restriction (like the web's `componentRestrictions.country`).
  Future<List<PlaceSuggestion>> autocomplete(
    String query, {
    String? countryCode,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    if (!usesGoogle) return _photonSearch(q, countryCode);
    final hasCountry = countryCode != null && countryCode.isNotEmpty;
    final json = await _getJson(_kAutocompleteUrl, {
      'input': q,
      'types': '(cities)',
      'language': _language,
      'sessiontoken': _session,
      if (hasCountry) 'components': 'country:${countryCode.toLowerCase()}',
    });
    return [
      for (final p in json['predictions'] as List<dynamic>? ?? const [])
        _suggestion(p as Map<String, dynamic>),
    ];
  }

  /// Resolves [suggestion] to city and country and ends the session.
  Future<PlacePick> details(PlaceSuggestion suggestion) async {
    if (suggestion.placeId.startsWith(_kPhotonPrefix)) {
      return _photonPick(suggestion);
    }
    final json = await _getJson(_kDetailsUrl, {
      'place_id': suggestion.placeId,
      'fields': 'address_component',
      'language': _language,
      'sessiontoken': _session,
    });
    _session = _newSessionToken();
    final result = json['result'] as Map<String, dynamic>? ?? const {};
    final components = [
      for (final c
          in result['address_components'] as List<dynamic>? ?? const [])
        PlaceComponent(
          name: ((c as Map<String, dynamic>)['long_name'] ?? '').toString(),
          types: [
            for (final t in c['types'] as List<dynamic>? ?? const [])
              t.toString(),
          ],
        ),
    ];
    return PlacePick.fromComponents(
      description: suggestion.fullText,
      components: components,
    );
  }

  PlaceSuggestion _suggestion(Map<String, dynamic> p) {
    final format =
        p['structured_formatting'] as Map<String, dynamic>? ?? const {};
    final full = (p['description'] ?? '').toString();
    return PlaceSuggestion(
      placeId: (p['place_id'] ?? '').toString(),
      primaryText: (format['main_text'] ?? full).toString(),
      secondaryText: (format['secondary_text'] ?? '').toString(),
      fullText: full,
    );
  }

  Future<Map<String, dynamic>> _getJson(
    String url,
    Map<String, String> params,
  ) async {
    final uri = Uri.parse(url)
        .replace(queryParameters: {...params, 'key': _key});
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(_kTimeout);
    Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw PlacesException(
        'HTTP_${response.statusCode}',
        'Unexpected response from Google Places.',
      );
    }
    final status = (json['status'] ?? '').toString();
    if (status == 'OK' || status == 'ZERO_RESULTS') return json;
    throw PlacesException(
      status.isEmpty ? 'HTTP_${response.statusCode}' : status,
      (json['error_message'] ?? '').toString(),
    );
  }

  Future<List<PlaceSuggestion>> _photonSearch(
    String query,
    String? countryCode,
  ) async {
    final uri = Uri.parse(_kPhotonUrl).replace(
      queryParameters: {
        'q': query,
        'limit': '${_kPhotonLimit * 2}',
        'lang': 'en',
        'layer': ['city', 'locality', 'district', 'county', 'state'],
      },
    );
    final response = await (_http ??= http.Client())
        .get(uri)
        .timeout(_kPhotonTimeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Places search failed (${response.statusCode})',
        uri,
      );
    }
    final features =
        (jsonDecode(response.body) as Map<String, dynamic>)['features']
            as List<dynamic>? ??
        const [];
    final wanted = countryCode?.toLowerCase();
    final seen = <String>{};
    final out = <PlaceSuggestion>[];
    for (final f in features) {
      final props =
          (f as Map<String, dynamic>)['properties'] as Map<String, dynamic>? ??
          const {};
      final name = (props['name'] ?? '').toString();
      if (name.isEmpty) continue;
      final country = (props['country'] ?? '').toString();
      if (wanted != null &&
          wanted.isNotEmpty &&
          (props['countrycode'] ?? '').toString().toLowerCase() != wanted) {
        continue;
      }
      final secondary = [
        for (final k in ['state', 'country'])
          if ((props[k] ?? '').toString().isNotEmpty && props[k] != name)
            props[k].toString(),
      ].join(', ');
      final full = secondary.isEmpty ? name : '$name, $secondary';
      if (!seen.add(full)) continue;
      out.add(
        PlaceSuggestion(
          placeId: '$_kPhotonPrefix$name|$country',
          primaryText: name,
          secondaryText: secondary,
          fullText: full,
        ),
      );
      if (out.length == _kPhotonLimit) break;
    }
    return out;
  }

  PlacePick _photonPick(PlaceSuggestion s) {
    final parts = s.placeId.substring(_kPhotonPrefix.length).split('|');
    return PlacePick(
      city: parts.first,
      country: parts.length > 1 ? parts[1] : '',
      description: s.fullText,
    );
  }
}
