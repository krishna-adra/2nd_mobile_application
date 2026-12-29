import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/agents/resume/resume_button.dart';
import '../../../json/professional/resume_builder_json.dart';
import '../../../models/professional/resume_builder/conversation_models.dart';
import '../../../services/api/api_exception.dart';
import '../../../store/professional/resume_builder_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/private_details_rules.dart';

/// Private Profile Details: the notice period and expected pay range. Only
/// the professional sees them; they are never shown to employers (web
/// `PrivateProfileDetailsCard` and `Resume_builder_private_details`).
class ResumePrivateDetailsScreen extends StatefulWidget {
  const ResumePrivateDetailsScreen({super.key});

  @override
  State<ResumePrivateDetailsScreen> createState() =>
      _ResumePrivateDetailsScreenState();
}

class _ResumePrivateDetailsScreenState
    extends State<ResumePrivateDetailsScreen> {
  late final Future<ResumeBuilderJson> _data = ResumeBuilderJson.load();
  PrivateDetails? _details;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String _notice = '';
  String _currency = 'INR';
  String _period = 'Year';
  final TextEditingController _min = TextEditingController();
  final TextEditingController _max = TextEditingController();
  String _error = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await context
          .read<ResumeBuilderStore>()
          .builder
          .privateDetails();
      if (mounted) _details = d;
    } on ApiException {
      // the card shows "Not added yet"
    }
    if (mounted) setState(() => _loading = false);
  }

  void _startEdit() {
    final d = _details ?? PrivateDetails.empty;
    _notice = d.noticePeriod;
    _currency = d.currency;
    _period = d.period;
    _min.text = d.payMin?.toString() ?? '';
    _max.text = d.payMax?.toString() ?? '';
    setState(() {
      _editing = true;
      _error = '';
    });
  }

  Future<void> _save() async {
    final check = checkPay(_min.text, _max.text);
    if (check.error != null) {
      setState(() => _error = check.error!);
      return;
    }
    final low = check.low;
    final high = check.high;
    setState(() {
      _saving = true;
      _error = '';
    });
    final details = PrivateDetails(
      noticePeriod: _notice,
      payMin: low,
      payMax: high,
      currency: _currency,
      period: _period,
    );
    try {
      await context.read<ResumeBuilderStore>().builder.savePrivateDetails(
        details,
      );
      if (!mounted) return;
      setState(() {
        _details = details;
        _editing = false;
        _saving = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.message);
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bg,
    appBar: AppBar(title: const Text('Private Profile Details')),
    body: SafeArea(
      child: FutureBuilder<ResumeBuilderJson>(
        future: _data,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null || _loading)
            return const Center(child: CircularProgressIndicator());
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            children: [_editing ? _form(data) : _view()],
          );
        },
      ),
    ),
  );

  Widget _view() {
    final d = _details ?? PrivateDetails.empty;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notice Period : ${d.noticePeriod.isEmpty ? 'Not added yet' : d.noticePeriod}',
            style: AppText.bodyLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Pay Range : ${d.payText.isEmpty ? 'Not added yet' : d.payText}',
            style: AppText.bodyLarge,
          ),
          const SizedBox(height: 6),
          const Text(
            'Only you can see these details. They are never shown to employers.',
            style: AppText.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          ResumeButton(label: 'Edit', isPrimary: true, onPressed: _startEdit),
        ],
      ),
    );
  }

  Widget _form(ResumeBuilderJson data) {
    final options = noticeOptionsFor(_notice, data.noticeOptions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Only you can see these details. They are never shown to employers.',
          style: AppText.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          initialValue: _notice.isEmpty ? '' : _notice,
          decoration: const InputDecoration(
            labelText: 'Notice period',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Not added yet')),
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: _saving ? null : (v) => setState(() => _notice = v ?? ''),
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text('Expected pay range', style: AppText.titleSmall),
        const SizedBox(height: 4),
        Row(
          children: [
            DropdownButton<String>(
              value: _currency,
              items: [
                for (final c in data.currencies)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _currency = v ?? _currency),
            ),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: _period,
              items: [
                for (final p in data.payPeriods)
                  DropdownMenuItem(
                    value: p,
                    child: Text('per ${p.toLowerCase()}'),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _period = v ?? _period),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _min,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Minimum',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _max,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Maximum',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        if (_error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ResumeButton(
              label: 'Cancel',
              onPressed: _saving
                  ? null
                  : () => setState(() => _editing = false),
            ),
            const SizedBox(width: 8),
            ResumeButton(
              label: 'Save',
              isPrimary: true,
              isBusy: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ],
    );
  }
}
