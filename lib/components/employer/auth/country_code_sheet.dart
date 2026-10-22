import 'package:flutter/material.dart';

import '../../../models/employer/country_dial_code.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/bare_input_decoration.dart';

const double _kSheetHeightFraction = 0.7;
const double _kSearchHeight = 52;
const double _kSearchRadius = 8;

/// Bottom sheet that lists countries with their calling codes and a search
/// box. Pops with the chosen [CountryDialCode].
Future<CountryDialCode?> showCountryCodeSheet(
  BuildContext context, {
  required List<CountryDialCode> countries,
  required CountryDialCode selected,
}) {
  return showModalBottomSheet<CountryDialCode>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CountryCodeSheet(countries: countries, selected: selected),
  );
}

class _CountryCodeSheet extends StatefulWidget {
  const _CountryCodeSheet({required this.countries, required this.selected});

  final List<CountryDialCode> countries;
  final CountryDialCode selected;

  @override
  State<_CountryCodeSheet> createState() => _CountryCodeSheetState();
}

class _CountryCodeSheetState extends State<_CountryCodeSheet> {
  String _query = '';

  void _handleQueryChanged(String value) =>
      setState(() => _query = value.trim().toLowerCase());

  List<CountryDialCode> get _matches => [
    for (final c in widget.countries)
      if (c.name.toLowerCase().contains(_query) ||
          c.dial.contains(_query.replaceFirst('+', '')))
        c,
  ];

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * _kSheetHeightFraction;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final matches = _matches;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  0,
                  AppSpacing.gutter,
                  AppSpacing.xs,
                ),
                child: Semantics(
                  header: true,
                  child: const Text('Country code', style: AppText.titleMedium),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: Container(
                  height: _kSearchHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(_kSearchRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          AppIcons.search,
                          size: 20,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: TextField(
                          onChanged: _handleQueryChanged,
                          style: AppText.bodyLarge,
                          decoration: bareInputDecoration(
                            hintText: 'Search country or code',
                            hintStyle: AppText.bodyLarge.copyWith(
                              color: AppColors.faint,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in matches)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutter,
                        ),
                        title: Text(c.name, style: AppText.bodyLarge),
                        subtitle: Text(c.label, style: AppText.bodySmall),
                        trailing: c.iso == widget.selected.iso
                            ? const Icon(
                                AppIcons.check,
                                color: AppColors.action,
                              )
                            : null,
                        selected: c.iso == widget.selected.iso,
                        onTap: () => Navigator.pop(context, c),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
