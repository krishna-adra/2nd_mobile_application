import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/employer/country_dial_code.dart';

const String _kCountryCodesAsset = 'assets/json/employer/country_codes.json';

List<CountryDialCode>? _cachedCodes;

/// Dial codes by country (the employer signup list, reused). Loaded once.
Future<List<CountryDialCode>> loadDialCodes() async {
  final cached = _cachedCodes;
  if (cached != null) return cached;
  final raw =
      jsonDecode(await rootBundle.loadString(_kCountryCodesAsset)) as List;
  return _cachedCodes = [
    for (final e in raw.whereType<Map<String, dynamic>>())
      CountryDialCode.fromJson(e),
  ];
}

/// True when the signup phone's country code does not belong to the chosen
/// location's [country] (web: `country !== phone_number_placed_country`, which
/// opens the location confirm). Codes shared by several countries (+1) match
/// any of them. With no country, or a code we have no entry for, there is no
/// evidence of a mismatch, so the user is not asked.
bool phoneLocationMismatch({
  required String country,
  required String countryCode,
  required List<CountryDialCode> codes,
}) {
  final place = country.trim().toLowerCase();
  final dial = countryCode.replaceAll(RegExp(r'\D'), '');
  if (place.isEmpty || dial.isEmpty) return false;
  final owners = codes.where((c) => c.dial == dial).toList();
  if (owners.isEmpty) return false;
  return !owners.any((c) => c.name.trim().toLowerCase() == place);
}
