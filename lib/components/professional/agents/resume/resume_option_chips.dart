import 'package:flutter/material.dart';

import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import 'resume_button.dart';

final RegExp _donePattern = RegExp(
  r"^(that['’]?s enough|i['’]?m done|skip\b|nothing else|none of these)",
  caseSensitive: false,
);

/// The options of a multi-select answer that "Use all" ticks (not the exit
/// buttons or "Add another ...").
List<String> useAllValues(List<String> options) => options
    .map((o) => o.trim())
    .where(
      (o) =>
          o.isNotEmpty &&
          o.toLowerCase() != 'use all' &&
          !_donePattern.hasMatch(o) &&
          !RegExp(r'^add\b', caseSensitive: false).hasMatch(o),
    )
    .toList();

/// The message sent for a multi-select answer: ticked options joined by
/// commas, with an exit option ("That's enough") joining them or "Skip"
/// replacing them (web `useResumeMessageBox`).
String multiAnswer(List<String> picked, String exit) {
  if (RegExp(r'^skip', caseSensitive: false).hasMatch(exit)) return exit;
  return [...picked.where((p) => p != exit), exit].join(', ');
}

/// Navi's option buttons under her message. Single choices answer at once;
/// a multi-select ticks options and sends them with Send. Only the latest
/// message keeps them enabled.
class ResumeOptionChips extends StatefulWidget {
  const ResumeOptionChips({
    super.key,
    required this.options,
    required this.multiple,
    required this.enabled,
    required this.onAnswer,
    this.preselected = const [],
  });

  final List<String> options;
  final bool multiple;
  final bool enabled;
  final ValueChanged<String> onAnswer;
  final List<String> preselected;

  @override
  State<ResumeOptionChips> createState() => _ResumeOptionChipsState();
}

class _ResumeOptionChipsState extends State<ResumeOptionChips> {
  late final Set<String> _picked = {...widget.preselected};

  void _tap(String option) {
    if (!widget.multiple) {
      widget.onAnswer(option);
      return;
    }
    if (option.toLowerCase() == 'use all') {
      setState(
        () => _picked
          ..clear()
          ..addAll(useAllValues(widget.options)),
      );
      return;
    }
    if (_donePattern.hasMatch(option)) {
      widget.onAnswer(multiAnswer(_picked.toList(), option));
      return;
    }
    setState(
      () => _picked.contains(option)
          ? _picked.remove(option)
          : _picked.add(option),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in widget.options)
                ChoiceChip(
                  label: Text(o, style: AppText.bodyMedium),
                  selected: widget.multiple && _picked.contains(o),
                  selectedColor: AppColors.primaryTint,
                  onSelected: enabled ? (_) => _tap(o) : null,
                ),
            ],
          ),
          if (widget.multiple && enabled)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ResumeButton(
                label: 'Send',
                isPrimary: true,
                onPressed: _picked.isEmpty
                    ? null
                    : () => widget.onAnswer(_picked.join(', ')),
              ),
            ),
        ],
      ),
    );
  }
}
