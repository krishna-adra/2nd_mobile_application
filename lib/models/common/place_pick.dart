const String _kCountryType = 'country';

/// One entry of a place's address components (name plus Google type tags).
class PlaceComponent {
  const PlaceComponent({required this.name, required this.types});

  final String name;
  final List<String> types;
}

/// A suggestion row in the location picker.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
    required this.fullText,
  });

  final String placeId;
  final String primaryText;
  final String secondaryText;
  final String fullText;
}

/// A chosen place, reduced to what the forms store.
class PlacePick {
  const PlacePick({
    required this.city,
    required this.country,
    required this.description,
  });

  /// Same derivation as the web: city is the first address component's long
  /// name, country the component typed "country". Falls back to [description]
  /// when Google returns no components.
  factory PlacePick.fromComponents({
    required String description,
    required List<PlaceComponent> components,
  }) {
    final city = components.isEmpty ? description : components.first.name;
    var country = '';
    for (final c in components) {
      if (c.types.contains(_kCountryType)) {
        country = c.name;
        break;
      }
    }
    return PlacePick(city: city, country: country, description: description);
  }

  final String city;
  final String country;
  final String description;
}
