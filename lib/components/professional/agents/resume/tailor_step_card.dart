import 'package:flutter/material.dart';

import '../../../../models/professional/resume_builder/tailor_models.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import 'resume_button.dart';
import 'tailor_card_context.dart';

List<String> _strs(Object? v) =>
    (v is List ? v : const []).map((e) => '$e').toList();

/// One customising step (a role, the skills, About, Relevant Experience): the
/// customised text, the original, and the choices accept / keep / change /
/// again (web `TailorStepCard`).
class TailorStepCard extends StatefulWidget {
  const TailorStepCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  State<TailorStepCard> createState() => _TailorStepCardState();
}

class _TailorStepCardState extends State<TailorStepCard> {
  bool _asking = false;
  final TextEditingController _feedback = TextEditingController();
  final Set<String> _ticked = {};
  final Set<String> _removed = {};

  Map<String, dynamic> get _card => widget.card;
  TailorCardContext get _ctx => widget.ctx;
  String get _version => '${_card['version_id']}';
  List<String> get _tailored => _strs(_card['tailored']);
  bool get _isList => _card['as_list'] == true;
  Map<String, dynamic>? get _pick => _card['pick'] is Map<String, dynamic>
      ? _card['pick'] as Map<String, dynamic>
      : null;
  List<String> get _pickOptions => _strs(_pick?['options']);
  bool get _removable =>
      _card['stage'] == 'skills' && _isList && _pick == null && _ctx.isLatest;

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  void _option(String key) {
    if (key == 'change') {
      setState(() => _asking = true);
    } else if (key == 'add_missing') {
      _ctx.tailor.missing({'version_id': _version, 'step': 'start'});
    } else if (key == 'accept' && _removable && _removed.isNotEmpty) {
      // "Use this" with some skills taken off: only the ones left go on the resume
      _ctx.tailor.step(
        versionId: _version,
        action: TailorAction.accept,
        selected: _tailored.where((n) => !_removed.contains(n)).toList(),
      );
    } else {
      final action = tailorActionOf(key);
      if (action != null) _ctx.tailor.step(versionId: _version, action: action);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = _strs(_card['jd_summary']);
    final original = _strs(_card['original']);
    final added = cardList(_card, 'added');
    final requirements = cardList(_card, 'requirements');
    final isLatest = _ctx.isLatest;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary.isNotEmpty) ...[
            Text(
              'What ${_card['target_title']} asks for',
              style: AppText.titleSmall,
            ),
            for (final t in summary) Text('• $t', style: AppText.bodyMedium),
            const SizedBox(height: 8),
          ],
          Text('${_card['heading'] ?? ''}', style: AppText.titleSmall),
          const SizedBox(height: 4),
          _body(),
          if (added.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Added because your experience shows it',
              style: AppText.titleSmall,
            ),
            for (final a in added)
              Text(
                '• ${a['name']}${(a['because'] ?? '').toString().isEmpty ? '' : ' · ${a['because']}'}',
                style: AppText.bodyMedium,
              ),
          ],
          if (_card['stage'] == 'relevant' && requirements.isNotEmpty)
            _requirements(requirements, isLatest),
          if (original.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'See your original',
                style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _isList
                        ? original.join(' · ')
                        : original.map((t) => '• $t').join('\n'),
                    style: AppText.bodyMedium,
                  ),
                ),
              ],
            ),
          if (_strs(_card['warnings']).isNotEmpty)
            const Text(
              'Please read this carefully; it may need your correction.',
              style: AppText.bodySmall,
            ),
          if (isLatest) _actions(),
        ],
      ),
    );
  }

  Widget _body() {
    if (_pickOptions.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_ctx.isLatest)
            Row(
              children: [
                TextButton(
                  onPressed: _ctx.busy
                      ? null
                      : () => setState(() => _ticked.addAll(_pickOptions)),
                  child: const Text('Select all'),
                ),
                TextButton(
                  onPressed: _ctx.busy ? null : () => setState(_ticked.clear),
                  child: const Text('Clear all'),
                ),
              ],
            ),
          for (final name in _pickOptions)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _ticked.contains(name),
              title: Text(name),
              onChanged: !_ctx.isLatest || _ctx.busy
                  ? null
                  : (v) => setState(
                      () =>
                          v == true ? _ticked.add(name) : _ticked.remove(name),
                    ),
            ),
        ],
      );
    }
    if (_removable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tap a skill to remove it from this resume (tap again to keep it).',
            style: AppText.bodySmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final name in _tailored)
                FilterChip(
                  label: Text(
                    name,
                    style: TextStyle(
                      decoration: _removed.contains(name)
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  selected: !_removed.contains(name),
                  onSelected: _ctx.busy
                      ? null
                      : (_) => setState(
                          () => _removed.contains(name)
                              ? _removed.remove(name)
                              : _removed.add(name),
                        ),
                ),
            ],
          ),
        ],
      );
    }
    if (_isList) return Text(_tailored.join(' · '), style: AppText.bodyMedium);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in _tailored) Text('• $t', style: AppText.bodyMedium),
      ],
    );
  }

  Widget _requirements(List<Map<String, dynamic>> requirements, bool isLatest) {
    const status = {
      'strong': 'your profile shows this',
      'partial': 'your profile partly shows this',
      'none': 'not on your profile yet',
    };
    final done = requirements.where((r) => r['status'] != 'none');
    final todo = requirements.where((r) => r['status'] == 'none');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (done.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '✓ Your profile supports these requirements',
            style: AppText.bodyMedium.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final r in done)
            Text(
              '✓ ${r['text']} · ${status[r['status']] ?? ''}',
              style: AppText.bodyMedium,
            ),
        ],
        if (todo.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            "○ Your profile doesn't show these yet, so the resume does not claim them."
            '${isLatest ? ' If you have any of them, tap "Add Missing Requirements" and I will add them to this customised resume only.' : ''}',
            style: AppText.bodyMedium.copyWith(
              color: AppColors.warning,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final r in todo)
            Text('○ ${r['text']}', style: AppText.bodyMedium),
        ],
      ],
    );
  }

  Widget _actions() {
    if (_pick != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ResumeButton(
              label: 'Confirm',
              isPrimary: true,
              onPressed: _ctx.busy || _ticked.isEmpty
                  ? null
                  : () {
                      _ctx.tailor.step(
                        versionId: _version,
                        action: TailorAction.pick,
                        selected: _ticked.toList(),
                      );
                      setState(_ticked.clear);
                    },
            ),
            ResumeButton(
              label: 'Skip',
              onPressed: _ctx.busy
                  ? null
                  : () {
                      _ctx.tailor.step(
                        versionId: _version,
                        action: TailorAction.pickSkip,
                      );
                      setState(_ticked.clear);
                    },
            ),
          ],
        ),
      );
    }
    if (_asking) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _feedback,
              enabled: !_ctx.busy,
              minLines: 3,
              maxLines: 6,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: _card['stage'] == 'relevant'
                    ? 'Add anything from your real experience that fits the points marked ○ (only what is true)'
                    : 'Tell me what to change (only what is true)',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ResumeButton(
                  label: 'Update',
                  isPrimary: true,
                  onPressed: _ctx.busy || _feedback.text.trim().isEmpty
                      ? null
                      : () {
                          final text = _feedback.text.trim();
                          setState(() => _asking = false);
                          _feedback.clear();
                          _ctx.tailor.step(
                            versionId: _version,
                            action: TailorAction.change,
                            feedback: text,
                          );
                        },
                ),
                ResumeButton(
                  label: 'Cancel',
                  onPressed: _ctx.busy
                      ? null
                      : () => setState(() {
                          _asking = false;
                          _feedback.clear();
                        }),
                ),
              ],
            ),
          ],
        ),
      );
    }
    final options = cardList(_card, 'options');
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < options.length; i++)
            ResumeButton(
              label: '${options[i]['label']}',
              isPrimary: i == 0,
              onPressed:
                  _ctx.busy ||
                      (options[i]['key'] == 'accept' &&
                          _removable &&
                          _removed.length >= _tailored.length)
                  ? null
                  : () => _option('${options[i]['key']}'),
            ),
        ],
      ),
    );
  }
}
