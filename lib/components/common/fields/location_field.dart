import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../public/app_icons.dart';
import '../../../services/common/places_service.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'field_frame.dart';
import 'field_requirement.dart';
import 'location_sheet.dart';
import './bare_input_decoration.dart';

const double _kSheetRadius = 28;

/// City/location input with Google Places autocomplete. Drawn like
/// [SelectField]; tapping opens a search sheet and [onSelected] receives the
/// [PlacePick]. Suggestions come from Google Places when `GOOGLE_PLACES_KEY`
/// is set, otherwise from the free Photon search.
class LocationField extends StatefulWidget {
  const LocationField({
    super.key,
    required this.label,
    required this.onSelected,
    this.hint = 'Select location',
    this.value,
    this.errorText,
    this.countryCode,
    this.enabled = true,
    this.service,
    this.requirement = FieldRequirement.none,
  });

  final String label;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String hint;

  /// City currently stored by the form.
  final String? value;
  final String? errorText;
  final ValueChanged<PlacePick> onSelected;

  /// Optional ISO alpha-2 country restriction, e.g. `in`.
  final String? countryCode;
  final bool enabled;

  /// Test seam; defaults to the key-configured [PlacesService].
  final PlacesService? service;

  @override
  State<LocationField> createState() => _LocationFieldState();
}

class _LocationFieldState extends State<LocationField> {
  late final PlacesService _service = widget.service ?? PlacesService();
  late final TextEditingController _controller = TextEditingController(
    text: widget.value ?? '',
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(LocationField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.value ?? '';
    if (!_service.isEnabled && next != _controller.text) {
      _controller.text = next;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _openPicker() async {
    final picked = await showModalBottomSheet<PlacePick>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(_kSheetRadius),
        ),
      ),
      builder: (_) => LocationSheet(
        title: widget.label,
        service: _service,
        countryCode: widget.countryCode,
      ),
    );
    if (picked != null) widget.onSelected(picked);
  }

  void _handleTyped(String text) {
    widget.onSelected(PlacePick(city: text, country: '', description: text));
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    final hintStyle = valueStyle.copyWith(color: AppColors.faint);
    if (!_service.isEnabled) {
      return FieldFrame(
        label: widget.label,
        requirement: widget.requirement,
        errorText: widget.errorText,
        isFocused: _focus.hasFocus,
        onTap: widget.enabled ? _focus.requestFocus : null,
        isFocusable: false,
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          enabled: widget.enabled,
          enableInteractiveSelection: true,
          textInputAction: TextInputAction.next,
          onChanged: _handleTyped,
          style: valueStyle,
          decoration: bareInputDecoration(
            hintText: widget.hint,
            hintStyle: hintStyle,
          ),
        ),
      );
    }
    final city = widget.value;
    final hasValue = city != null && city.isNotEmpty;
    return FieldFrame(
      label: widget.label,
      requirement: widget.requirement,
      errorText: widget.errorText,
      onTap: widget.enabled ? _openPicker : null,
      child: Row(
        children: [
          Expanded(
            child: Text(
              hasValue ? city : widget.hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: hasValue ? valueStyle : hintStyle,
            ),
          ),
          const Icon(AppIcons.location, color: AppColors.muted),
        ],
      ),
    );
  }
}
