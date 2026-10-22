import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../models/employer/employer_checkout_details.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/common/validators.dart';
import '../../common/cards/surface_card.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/location_field.dart';
import 'checkout_gst_choice.dart';
import '../../common/fields/field_requirement.dart';

const double _kCardPadding = 18;
const double _kFieldGap = 16;
const String _kGstHint =
    'If you are exempt, email your GST exemption certificate to our support team.';

/// "Payment details" of checkout: the read-only account names and the
/// billing address, city, ZIP code and (for rupee payments) GST answers.
class CheckoutBillingCard extends StatefulWidget {
  const CheckoutBillingCard({
    super.key,
    required this.details,
    required this.errors,
    required this.isRupees,
    required this.onAddressChanged,
    required this.onLocationChanged,
    required this.onZipChanged,
    required this.onGstExemptChanged,
    required this.onGstDetailsChanged,
  });

  final EmployerCheckoutDetails details;
  final FormErrors errors;
  final bool isRupees;
  final ValueChanged<String> onAddressChanged;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<String> onZipChanged;
  final ValueChanged<String> onGstExemptChanged;
  final ValueChanged<String> onGstDetailsChanged;

  @override
  State<CheckoutBillingCard> createState() => _CheckoutBillingCardState();
}

class _CheckoutBillingCardState extends State<CheckoutBillingCard> {
  late final _firm = TextEditingController(text: widget.details.firmName);
  late final _first = TextEditingController(text: widget.details.firstName);
  late final _last = TextEditingController(text: widget.details.lastName);
  late final _address = TextEditingController(text: widget.details.address);
  late final _zip = TextEditingController(text: widget.details.zipCode);
  late final _gst = TextEditingController(text: widget.details.gstDetails);

  @override
  void dispose() {
    for (final controller in [_firm, _first, _last, _address, _zip, _gst]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handlePlaceSelected(PlacePick place) => widget.onLocationChanged(
    place.country.isEmpty ? place.city : '${place.city}, ${place.country}',
  );

  @override
  Widget build(BuildContext context) {
    final errors = widget.errors;
    final details = widget.details;
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Payment details',
              style: AppText.titleSmall.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _firm,
            label: 'Name of the firm',
            requirement: FieldRequirement.required,
            hint: '',
            isReadOnly: true,
            errorText: errors['name_of_firm'],
          ),
          const SizedBox(height: _kFieldGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _first,
                  label: 'First name',
                  requirement: FieldRequirement.required,
                  hint: '',
                  isReadOnly: true,
                  errorText: errors['first_name'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  controller: _last,
                  label: 'Last name',
                  requirement: FieldRequirement.required,
                  hint: '',
                  isReadOnly: true,
                  errorText: errors['last_name'],
                ),
              ),
            ],
          ),
          const SizedBox(height: _kFieldGap),
          AppTextField(
            controller: _address,
            label: 'Address',
            requirement: FieldRequirement.required,
            hint: 'Enter street name',
            autofillHints: const [AutofillHints.streetAddressLine1],
            onChanged: widget.onAddressChanged,
            errorText: errors['address'],
          ),
          const SizedBox(height: _kFieldGap),
          LocationField(
            label: 'City',
            requirement: FieldRequirement.required,
            hint: 'Enter city',
            value: details.location,
            errorText: errors['location'],
            onSelected: _handlePlaceSelected,
          ),
          const SizedBox(height: _kFieldGap),
          AppTextField(
            controller: _zip,
            label: 'ZIP code',
            requirement: FieldRequirement.required,
            hint: 'Enter ZIP code',
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.postalCode],
            onChanged: widget.onZipChanged,
            errorText: errors['zip_code'],
          ),
          if (widget.isRupees) ...[
            const SizedBox(height: _kFieldGap),
            CheckoutGstChoice(
              value: details.gstExempt,
              onChanged: widget.onGstExemptChanged,
              errorText: errors['gst_exempt'],
            ),
            if (details.needsGstDetails) ...[
              const SizedBox(height: _kFieldGap),
              AppTextField(
                controller: _gst,
                label: 'GST details',
                requirement: FieldRequirement.required,
                hint: '22AAAAA0000A1Z5',
                helperText: _kGstHint,
                textInputAction: TextInputAction.done,
                onChanged: widget.onGstDetailsChanged,
                errorText: errors['gst_details'],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
