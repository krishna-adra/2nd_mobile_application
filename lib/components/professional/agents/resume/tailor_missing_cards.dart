import 'package:flutter/material.dart';

import '../../../../stylesheet/app_text.dart';
import 'resume_button.dart';
import 'tailor_card_context.dart';

/// Add Missing Requirements, step 1: the roles (tick one or several, then
/// Continue) or Add Missing Skills / Overall Professional Experience / Nothing
/// more to add (web `TailorMissingSectionsCard`).
class TailorMissingSectionsCard extends StatefulWidget {
  const TailorMissingSectionsCard({
    super.key,
    required this.card,
    required this.ctx,
  });

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  State<TailorMissingSectionsCard> createState() =>
      _TailorMissingSectionsCardState();
}

class _TailorMissingSectionsCardState extends State<TailorMissingSectionsCard> {
  final Set<String> _ticked = {};

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    if (!ctx.isLatest) return const SizedBox.shrink();
    final card = widget.card;
    final version = card['version_id'];
    final options = cardList(card, 'options');
    if (card['multiple'] == true) {
      final skip = card['skip'] is Map<String, dynamic>
          ? card['skip'] as Map<String, dynamic>
          : null;
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in options)
                  FilterChip(
                    label: Text('${o['label']}'),
                    selected: _ticked.contains('${o['key']}'),
                    onSelected: ctx.busy
                        ? null
                        : (v) => setState(
                            () => v
                                ? _ticked.add('${o['key']}')
                                : _ticked.remove('${o['key']}'),
                          ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ResumeButton(
                  label: 'Continue',
                  isPrimary: true,
                  onPressed: ctx.busy || _ticked.isEmpty
                      ? null
                      : () {
                          final chosen = options.where(
                            (o) => _ticked.contains('${o['key']}'),
                          );
                          ctx.tailor.missing(
                            {
                              'version_id': version,
                              'step': 'section',
                              'section': 'roles',
                              'roles': chosen.map((o) => o['key']).toList(),
                            },
                            label: chosen
                                .map((o) => '${o['label']}')
                                .join(', '),
                          );
                        },
                ),
                if (skip != null)
                  ResumeButton(
                    label: '${skip['label']}',
                    onPressed: ctx.busy
                        ? null
                        : () => ctx.tailor.missing({
                            'version_id': version,
                            'step': 'section',
                            'section': skip['key'],
                          }, label: '${skip['label']}'),
                  ),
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
          for (final o in options)
            ResumeButton(
              label: '${o['label']}',
              onPressed: ctx.busy
                  ? null
                  : () => ctx.tailor.missing({
                      'version_id': version,
                      'step': 'section',
                      'section': o['key'],
                    }, label: '${o['label']}'),
            ),
        ],
      ),
    );
  }
}

/// Step 2: the user writes the details (only what is true).
class TailorMissingInputCard extends StatefulWidget {
  const TailorMissingInputCard({
    super.key,
    required this.card,
    required this.ctx,
  });

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  State<TailorMissingInputCard> createState() => _TailorMissingInputCardState();
}

class _TailorMissingInputCardState extends State<TailorMissingInputCard> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    if (!ctx.isLatest) return const SizedBox.shrink();
    final card = widget.card;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _text,
            enabled: !ctx.busy,
            minLines: 5,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: '${card['placeholder'] ?? 'Write only what is true'}',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ResumeButton(
                label: 'Submit Details',
                isPrimary: true,
                onPressed: ctx.busy || _text.text.trim().length < 3
                    ? null
                    : () => ctx.tailor.missing({
                        'version_id': card['version_id'],
                        'step': 'details',
                        'section': card['section'],
                        'text': _text.text.trim(),
                      }),
              ),
              ResumeButton(
                label: 'Cancel',
                onPressed: ctx.busy
                    ? null
                    : () => ctx.tailor.missing({
                        'version_id': card['version_id'],
                        'step': 'cancel',
                      }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Step 3: what would be added; nothing is saved until Confirm & Update. Edit
/// changes the text here first (one line per bullet or skill).
class TailorMissingReviewCard extends StatefulWidget {
  const TailorMissingReviewCard({
    super.key,
    required this.card,
    required this.ctx,
  });

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  State<TailorMissingReviewCard> createState() =>
      _TailorMissingReviewCardState();
}

class _TailorMissingReviewCardState extends State<TailorMissingReviewCard> {
  bool _editing = false;
  final TextEditingController _draft = TextEditingController();

  Map<String, dynamic> get _card => widget.card;
  bool get _isSkills => _card['section'] == 'skills';
  bool get _isAbout => _card['section'] == 'overall';
  List<String> get _additions =>
      (_card['additions'] as List? ?? const []).map((e) => '$e').toList();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  List<String> _editedLines() {
    final text = _draft.text;
    final lines = _isAbout
        ? [text.trim()]
        : text
              .split(_isSkills ? RegExp(r'[\n,]+') : RegExp(r'\n+'))
              .map((l) => l.replaceFirst(RegExp(r'^[\s•\-–]+'), '').trim())
              .toList();
    return lines.where((l) => l.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final isLatest = ctx.isLatest;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_card['label'] ?? ''}', style: AppText.titleSmall),
          if (_editing && isLatest) ...[
            TextField(
              controller: _draft,
              enabled: !ctx.busy,
              minLines: _isSkills ? 3 : 6,
              maxLines: 10,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            Text(
              _isSkills
                  ? 'One skill per line, or separated by commas.'
                  : _isAbout
                  ? 'Edit the text, then confirm.'
                  : 'One bullet per line.',
              style: AppText.bodySmall,
            ),
          ] else if (_isSkills)
            Text(_additions.join(' · '), style: AppText.bodyMedium)
          else
            for (final a in _additions) Text('• $a', style: AppText.bodyMedium),
          if (isLatest) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ResumeButton(
                  label: 'Confirm & Update',
                  isPrimary: true,
                  onPressed: ctx.busy || (_editing && _editedLines().isEmpty)
                      ? null
                      : () => ctx.tailor.missing({
                          'version_id': _card['version_id'],
                          'step': 'confirm',
                          'section': _card['section'],
                          if (_editing) 'additions': _editedLines(),
                        }),
                ),
                if (!_editing && _card['editable'] != false)
                  ResumeButton(
                    label: 'Edit',
                    onPressed: ctx.busy
                        ? null
                        : () => setState(() {
                            _draft.text = _additions.join(
                              _isAbout ? ' ' : '\n',
                            );
                            _editing = true;
                          }),
                  ),
                ResumeButton(
                  label: 'Cancel',
                  onPressed: ctx.busy
                      ? null
                      : () => ctx.tailor.missing({
                          'version_id': _card['version_id'],
                          'step': 'cancel',
                        }),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
