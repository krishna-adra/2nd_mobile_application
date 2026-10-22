import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../public/app_icons.dart';
import '../../../services/common/places_service.dart';
import '../../../store/common/places_search_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kSheetHeightFraction = 0.7;
const double _kSearchRadius = 8;
const String _kGoogleCredit = 'Powered by Google';
const String _kFallbackCredit = 'Powered by OpenStreetMap';

/// Bottom sheet body for [LocationField]: search box, suggestions, and a
/// Google attribution footer. Pops with the chosen [PlacePick].
class LocationSheet extends StatefulWidget {
  const LocationSheet({
    super.key,
    required this.title,
    required this.service,
    this.countryCode,
  });

  final String title;
  final PlacesService service;
  final String? countryCode;

  @override
  State<LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<LocationSheet> {
  late final PlacesSearchStore _store = PlacesSearchStore(
    service: widget.service,
    countryCode: widget.countryCode,
  );
  bool _resolving = false;
  String? _resolveError;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _handlePick(PlaceSuggestion s) async {
    setState(() {
      _resolving = true;
      _resolveError = null;
    });
    try {
      final pick = await _store.pick(s);
      if (mounted) Navigator.pop(context, pick);
    } catch (e) {
      if (mounted) {
        setState(() {
          _resolving = false;
          _resolveError = describePlacesError(e);
        });
      }
    }
  }

  Widget _buildList() {
    return ListView(
      children: [
        for (final s in _store.suggestions)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutter,
            ),
            leading: const Icon(AppIcons.location, color: AppColors.muted),
            title: Text(s.primaryText, style: AppText.bodyLarge),
            subtitle: s.secondaryText.isEmpty
                ? null
                : Text(s.secondaryText, style: AppText.bodyMedium),
            onTap: () => _handlePick(s),
          ),
      ],
    );
  }

  Widget _body() {
    if (_resolving) return const Center(child: CircularProgressIndicator());
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final failure =
            _resolveError ??
            (_store.status == PlacesSearchStatus.error
                ? _store.errorMessage
                : null);
        if (_resolveError != null ||
            _store.status == PlacesSearchStatus.error) {
          final reason = (failure == null || failure.isEmpty)
              ? 'Check your connection and try again.'
              : failure;
          return _Message(
            icon: AppIcons.wifiOff,
            text: 'Could not load locations.\n$reason',
          );
        }
        return switch (_store.status) {
          PlacesSearchStatus.idle => const _Message(
            icon: AppIcons.search,
            text: 'Start typing a city or place.',
          ),
          PlacesSearchStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          PlacesSearchStatus.empty => const _Message(
            icon: AppIcons.location,
            text: 'No matching locations found.',
          ),
          _ => _buildList(),
        };
      },
    );
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(_kSearchRadius),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * _kSheetHeightFraction;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: height,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: Text(widget.title, style: AppText.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.gutter),
                child: TextField(
                  autofocus: true,
                  onChanged: _store.onQueryChanged,
                  style: AppText.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Search location',
                    hintStyle: AppText.bodyLarge.copyWith(
                      color: AppColors.faint,
                    ),
                    prefixIcon: const Icon(
                      AppIcons.search,
                      color: AppColors.muted,
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    border: _border(AppColors.border),
                    enabledBorder: _border(AppColors.border),
                    focusedBorder: _border(AppColors.primary, 1.5),
                  ),
                ),
              ),
              Expanded(child: _body()),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Center(
                  child: Text(
                    widget.service.usesGoogle
                        ? _kGoogleCredit
                        : _kFallbackCredit,
                    style: AppText.bodySmall,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.muted, size: 32),
            const SizedBox(height: AppSpacing.xs),
            Text(text, textAlign: TextAlign.center, style: AppText.bodyMedium),
          ],
        ),
      ),
    );
  }
}
