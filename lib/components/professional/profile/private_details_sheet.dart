import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../json/professional/resume_builder_json.dart';
import '../../../models/professional/resume_builder/conversation_models.dart';
import '../../../store/professional/profile_resume_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/professional/private_details_rules.dart';
import 'profile_select_field.dart';
import 'profile_sheet.dart';
import 'profile_text_field.dart';
import 'sheet_footer.dart';

const String kNotAddedYet = 'Not added yet';
const String kPrivateNote =
    'Only you can see these details. They are never shown to employers.';

String _periodLabel(String period) => 'per ${period.toLowerCase()}';

/// Edit the notice period and expected pay range (web
/// `Resume_builder_private_details`). Pops `true` once saved.
class PrivateDetailsSheet extends StatefulWidget {
  const PrivateDetailsSheet({super.key, required this.data, this.details});

  final ResumeBuilderJson data;
  final PrivateDetails? details;

  static Future<bool?> show(
    BuildContext context, {
    required ResumeBuilderJson data,
    PrivateDetails? details,
  }) => ProfileSheet.show<bool>(
    context,
    (_) => PrivateDetailsSheet(data: data, details: details),
  );

  @override
  State<PrivateDetailsSheet> createState() => _PrivateDetailsSheetState();
}

class _PrivateDetailsSheetState extends State<PrivateDetailsSheet> {
  late final PrivateDetails _start = widget.details ?? PrivateDetails.empty;
  late String _notice = _start.noticePeriod;
  late String _currency = _start.currency;
  late String _period = _start.period;
  late final _min = TextEditingController(text: _startText(_start.payMin));
  late final _max = TextEditingController(text: _startText(_start.payMax));
  String? _error;
  bool _busy = false;

  static String _startText(num? v) => v == null
      ? ''
      : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final check = checkPay(_min.text, _max.text);
    if (check.error != null) {
      setState(() => _error = check.error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<ProfileResumeStore>().saveDetails(
      PrivateDetails(
        noticePeriod: _notice,
        payMin: check.low,
        payMax: check.high,
        currency: _currency,
        period: _period,
      ),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final notices = [
      kNotAddedYet,
      ...noticeOptionsFor(_notice, widget.data.noticeOptions),
    ];
    return ProfileSheet(
      title: 'Private Profile Details',
      footer: SheetFooter(
        primaryLabel: 'Save',
        onPrimary: _save,
        secondaryLabel: 'Cancel',
        onSecondary: () => Navigator.pop(context),
        isBusy: _busy,
      ),
      children: [
        const Text(kPrivateNote, style: AppText.bodySmall),
        ProfileSelectField(
          label: 'Notice period',
          options: notices,
          value: _notice.isEmpty ? kNotAddedYet : _notice,
          isEnabled: !_busy,
          onChanged: (v) => setState(() {
            _notice = v == null || v == kNotAddedYet ? '' : v;
            _error = null;
          }),
        ),
        ProfileSelectField(
          label: 'Currency',
          options: widget.data.currencies,
          value: _currency,
          isEnabled: !_busy,
          onChanged: (v) => setState(() => _currency = v ?? _currency),
        ),
        Row(
          children: [
            Expanded(child: _payField(_min, 'Minimum')),
            const SizedBox(width: 12),
            Expanded(child: _payField(_max, 'Maximum')),
          ],
        ),
        ProfileSelectField(
          label: 'Per',
          options: [for (final p in widget.data.payPeriods) _periodLabel(p)],
          value: _periodLabel(_period),
          isEnabled: !_busy,
          onChanged: (v) => setState(() {
            for (final p in widget.data.payPeriods) {
              if (_periodLabel(p) == v) _period = p;
            }
          }),
        ),
        if (_error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }

  Widget _payField(TextEditingController controller, String label) =>
      ProfileTextField(
        controller: controller,
        label: label,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      );
}
