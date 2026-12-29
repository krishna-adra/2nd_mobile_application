import 'package:flutter/material.dart';

import '../../../../stylesheet/app_text.dart';
import 'resume_button.dart';
import 'tailor_card_context.dart';

const int _kMinTitleChars = 3;

/// How to give the job: pick from jobs on 2ndCareers, paste a description,
/// type a title or a domain (web `TailorChoiceCard`).
class TailorChoiceCard extends StatefulWidget {
  const TailorChoiceCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  State<TailorChoiceCard> createState() => _TailorChoiceCardState();
}

class _TailorChoiceCardState extends State<TailorChoiceCard> {
  String _mode = '';
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _valid {
    final n = _text.text.trim().length;
    return _mode == 'title' || _mode == 'domain'
        ? n >= _kMinTitleChars
        : n >= widget.ctx.data.minJobDescriptionChars;
  }

  void _back() => setState(() {
    _mode = '';
    _text.clear();
  });

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    if (!ctx.isLatest) return const SizedBox.shrink();
    if (_mode.isNotEmpty) {
      final isJd = _mode == 'jd';
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _text,
              enabled: !ctx.busy,
              minLines: isJd ? 6 : 1,
              maxLines: isJd ? 10 : 1,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: isJd
                    ? 'Paste the whole job description here'
                    : (_mode == 'domain'
                          ? 'For example: CFO, CTO, NGO finance jobs'
                          : 'For example: Chief Financial Officer'),
              ),
            ),
            if (isJd && _text.text.trim().isNotEmpty && !_valid)
              const Text(
                'Please paste the full description (a few lines at least).',
                style: AppText.bodySmall,
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ResumeButton(
                  label: _mode == 'domain'
                      ? 'Show typical requirements'
                      : 'Customise my resume',
                  isPrimary: true,
                  onPressed: ctx.busy || !_valid
                      ? null
                      : () => ctx.tailor.target({
                          'kind': _mode,
                          'text': _text.text.trim(),
                        }),
                ),
                ResumeButton(label: 'Back', onPressed: ctx.busy ? null : _back),
              ],
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in cardList(widget.card, 'options'))
            ResumeButton(
              label: '${option['label']}',
              onPressed: ctx.busy
                  ? null
                  : () => option['key'] == 'jobs'
                        ? ctx.tailor.jobs()
                        : setState(() => _mode = '${option['key']}'),
            ),
        ],
      ),
    );
  }
}

/// "None of these": type the job wanted and the open jobs that match show.
class TailorJobSearchCard extends StatefulWidget {
  const TailorJobSearchCard({super.key, required this.ctx});

  final TailorCardContext ctx;

  @override
  State<TailorJobSearchCard> createState() => _TailorJobSearchCardState();
}

class _TailorJobSearchCardState extends State<TailorJobSearchCard> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (_text.text.trim().length >= 2)
      widget.ctx.tailor.searchJobs(_text.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    if (!ctx.isLatest) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _text,
            enabled: !ctx.busy,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'For example: Finance Manager',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ResumeButton(
                label: 'Find jobs',
                isPrimary: true,
                onPressed: ctx.busy || _text.text.trim().length < 2
                    ? null
                    : _submit,
              ),
              ResumeButton(
                label: 'Other ways to start',
                onPressed: ctx.busy ? null : ctx.tailor.choices,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A broad domain: the user confirms or edits the typical requirements first.
class TailorDomainCard extends StatefulWidget {
  const TailorDomainCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  State<TailorDomainCard> createState() => _TailorDomainCardState();
}

class _TailorDomainCardState extends State<TailorDomainCard> {
  late final List<String> _items = [
    for (final r in (widget.card['requirements'] as List? ?? const [])) '$r',
  ];
  final TextEditingController _added = TextEditingController();

  @override
  void dispose() {
    _added.dispose();
    super.dispose();
  }

  void _add() {
    final text = _added.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add(text);
      _added.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    if (!ctx.isLatest) return const SizedBox.shrink();
    final cleaned = _items
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final tips = (widget.card['tips'] as List? ?? const [])
        .map((e) => '$e')
        .toList();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Typical requirements for ${widget.card['domain']}',
            style: AppText.titleSmall,
          ),
          for (var i = 0; i < _items.length; i++)
            Row(
              key: ObjectKey('$i-${_items.length}'),
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _items[i],
                    enabled: !ctx.busy,
                    onChanged: (v) => _items[i] = v,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove this requirement',
                  icon: const Icon(Icons.close),
                  onPressed: ctx.busy
                      ? null
                      : () => setState(() => _items.removeAt(i)),
                ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _added,
                  enabled: !ctx.busy,
                  onSubmitted: (_) => _add(),
                  decoration: const InputDecoration(
                    hintText: 'Add a requirement',
                  ),
                ),
              ),
              TextButton(
                onPressed: ctx.busy ? null : _add,
                child: const Text('Add'),
              ),
            ],
          ),
          if (tips.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('How the resume should look', style: AppText.titleSmall),
            for (final t in tips) Text('• $t', style: AppText.bodyMedium),
          ],
          const SizedBox(height: 8),
          ResumeButton(
            label: 'Confirm and customise my resume',
            isPrimary: true,
            onPressed: ctx.busy || cleaned.isEmpty
                ? null
                : () => ctx.tailor.target({
                    'kind': 'domain',
                    'text': widget.card['domain'],
                    'requirements': cleaned,
                  }),
          ),
        ],
      ),
    );
  }
}
