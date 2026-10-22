/// One filter chip of the Learn tab (and its "Browse by format" card).
class LearnSection {
  const LearnSection({required this.key, required this.label, this.unit = ''});

  factory LearnSection.fromJson(Map<String, dynamic> json) => LearnSection(
    key: json['key'] as String,
    label: json['label'] as String,
    unit: (json['unit'] ?? '') as String,
  );

  final String key;
  final String label;

  /// Noun for the item count under the card, e.g. "videos".
  final String unit;
}

/// Keys of `learn.json` sections that the Learn tab switches on.
abstract final class LearnSectionKey {
  static const featured = 'featured';
  static const live = 'live';
  static const onDemand = 'on_demand';
  static const resources = 'resources';
  static const perspectives = 'perspectives';
}
