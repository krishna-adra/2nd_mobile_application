import 'package:flutter/material.dart';

import '../../../models/professional/learn_section.dart';
import '../../../public/app_icons.dart';
import 'format_card.dart';

const double _kRowGap = 10;

const Map<String, IconData> _icons = {
  LearnSectionKey.onDemand: AppIcons.play,
  LearnSectionKey.resources: AppIcons.menuBook,
  LearnSectionKey.perspectives: AppIcons.article,
};

/// Format rows (on demand, resources, perspectives) that jump to the
/// matching Learn section.
class FormatGrid extends StatelessWidget {
  const FormatGrid({
    super.key,
    required this.sections,
    required this.counts,
    required this.onSelect,
  });

  /// The sections that have a format row.
  final List<LearnSection> sections;

  /// Item count per section key.
  final Map<String, int> counts;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final tiles = sections.where((s) => _icons.containsKey(s.key)).toList();
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(height: _kRowGap),
          FormatCard(
            icon: _icons[tiles[i].key]!,
            label: tiles[i].label,
            caption: tiles[i].unit,
            count: counts[tiles[i].key] ?? 0,
            onTap: () => onSelect(tiles[i].key),
          ),
        ],
      ],
    );
  }
}
