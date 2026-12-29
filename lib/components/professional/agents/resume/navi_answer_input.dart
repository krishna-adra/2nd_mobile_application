import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_dates.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'month_year_picker.dart';
import 'resume_button.dart';

/// The answer widget Navi asked for that has no option-button form: a
/// month / year, a date range, certificate dates or a pay range. The pick is
/// sent as a normal chat message, e.g. "Jul 2015 – Present" (web
/// `NaviAnswerInput`).
class NaviAnswerInput extends StatefulWidget {
  const NaviAnswerInput({
    super.key,
    required this.input,
    required this.data,
    required this.onAnswer,
    this.disabled = false,
  });

  final Map<String, dynamic> input;
  final ResumeBuilderJson data;
  final ValueChanged<String> onAnswer;
  final bool disabled;

  @override
  State<NaviAnswerInput> createState() => _NaviAnswerInputState();
}

class _NaviAnswerInputState extends State<NaviAnswerInput> {
  late MonthYear _start = MonthYear.known(widget.input['start']);
  late MonthYear _end = MonthYear.known(widget.input['end']);
  late bool _present =
      widget.input['present'] == true ||
      RegExp(
        r'^present$',
        caseSensitive: false,
      ).hasMatch('${widget.input['end'] ?? ''}');
  late MonthYear _single = MonthYear.known(widget.input['issue']);
  late MonthYear _expiry = MonthYear.known(widget.input['expiry']);
  late String _currency = (widget.input['currency'] ?? 'INR').toString();
  late String _period = (widget.input['period'] ?? 'Year').toString();
  String _low = '';
  String _high = '';

  String get _type => (widget.input['type'] ?? '').toString();
  List<String> get _months => widget.data.months;

  void _skip() => widget.onAnswer('Skip');

  @override
  Widget build(BuildContext context) {
    final body = switch (_type) {
      'month_year' => _monthYear(),
      'certificate_dates' => _certificate(),
      'date_range' => _range(),
      'pay_range' => _pay(),
      _ => null,
    };
    if (body == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: body,
    );
  }

  Widget _actions(String confirm, VoidCallback? onConfirm) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ResumeButton(
          label: confirm,
          isPrimary: true,
          onPressed: widget.disabled ? null : onConfirm,
        ),
        ResumeButton(label: 'Skip', onPressed: widget.disabled ? null : _skip),
      ],
    ),
  );

  Widget _error(String message) => message.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            message,
            style: AppText.bodySmall.copyWith(color: AppColors.error),
          ),
        );

  Widget _monthYear() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MonthYearPicker(
        label: (widget.input['label'] ?? 'Date').toString(),
        months: _months,
        value: _single,
        onChanged: (v) => setState(() => _single = v),
        enabled: !widget.disabled,
      ),
      _actions(
        'Confirm date',
        _single.hasDate ? () => widget.onAnswer(_single.label(_months)) : null,
      ),
    ],
  );

  Widget _certificate() {
    final expiryError =
        !_present &&
            _single.hasDate &&
            _expiry.hasDate &&
            _expiry.index < _single.index
        ? 'The expiry date is before the issue date.'
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonthYearPicker(
          label: 'Issue date',
          months: _months,
          value: _single,
          onChanged: (v) => setState(() => _single = v),
          enabled: !widget.disabled && !_present,
        ),
        const SizedBox(height: 8),
        MonthYearPicker(
          label: 'Expiry date (optional)',
          months: _months,
          value: _expiry,
          onChanged: (v) => setState(() => _expiry = v),
          enabled: !widget.disabled && !_present,
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _present,
          onChanged: widget.disabled
              ? null
              : (v) => setState(() => _present = v ?? false),
          title: const Text('Pursuing'),
        ),
        _error(expiryError),
        _actions(
          'Confirm dates',
          (!_present && !_single.hasDate) || expiryError.isNotEmpty
              ? null
              : () => widget.onAnswer(
                  _present
                      ? 'Pursuing'
                      : 'Issue date: ${_single.label(_months)}'
                            '${_expiry.hasDate ? '; Expiry date: ${_expiry.label(_months)}' : ''}',
                ),
        ),
      ],
    );
  }

  Widget _range() {
    final error = dateRangeError(_start, _end, isPresent: _present);
    final ready = _start.hasDate && (_present || _end.hasDate) && error.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonthYearPicker(
          label: (widget.input['start_label'] ?? 'Start date').toString(),
          months: _months,
          value: _start,
          onChanged: (v) => setState(() => _start = v),
          enabled: !widget.disabled,
        ),
        const SizedBox(height: 8),
        MonthYearPicker(
          label: (widget.input['end_label'] ?? 'End date').toString(),
          months: _months,
          value: _end,
          onChanged: (v) => setState(() => _end = v),
          enabled: !widget.disabled && !_present,
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _present,
          onChanged: widget.disabled
              ? null
              : (v) => setState(() => _present = v ?? false),
          title: Text(
            (widget.input['present_label'] ?? 'I still work here').toString(),
          ),
        ),
        _error(error),
        _actions(
          'Confirm dates',
          ready
              ? () => widget.onAnswer(
                  '${_start.label(_months)} – ${_present ? 'Present' : _end.label(_months)}',
                )
              : null,
        ),
      ],
    );
  }

  Widget _counter(String label, String value, ValueChanged<String> onChanged) {
    final step = payStep(_currency, _period);
    void bump(int direction) {
      final next = ((int.tryParse(value) ?? 0) + direction * step).clamp(
        0,
        1 << 40,
      );
      onChanged('$next');
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Decrease $label',
            onPressed: widget.disabled ? null : () => bump(-1),
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: TextFormField(
              key: ValueKey('$label-$value'),
              initialValue: value,
              enabled: !widget.disabled,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                labelText: label,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => onChanged(v.replaceAll(RegExp(r'[^\d]'), '')),
            ),
          ),
          IconButton(
            tooltip: 'Increase $label',
            onPressed: widget.disabled ? null : () => bump(1),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _pay() {
    final error =
        _low.isNotEmpty &&
            _high.isNotEmpty &&
            (int.tryParse(_high) ?? 0) < (int.tryParse(_low) ?? 0)
        ? 'The maximum cannot be lower than the minimum.'
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _counter('Minimum', _low, (v) => setState(() => _low = v)),
        _counter('Maximum', _high, (v) => setState(() => _high = v)),
        Row(
          children: [
            DropdownButton<String>(
              value: _currency,
              items: [
                for (final c in widget.data.currencies)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: widget.disabled
                  ? null
                  : (v) => setState(() => _currency = v ?? _currency),
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: _period,
              items: [
                for (final p in widget.data.payPeriods)
                  DropdownMenuItem(
                    value: p,
                    child: Text('per ${p.toLowerCase()}'),
                  ),
              ],
              onChanged: widget.disabled
                  ? null
                  : (v) => setState(() => _period = v ?? _period),
            ),
          ],
        ),
        _error(error),
        _actions(
          'Confirm pay',
          (_low.isEmpty && _high.isEmpty) || error.isNotEmpty
              ? null
              : () =>
                    widget.onAnswer(payAnswer(_currency, _period, _low, _high)),
        ),
      ],
    );
  }
}
