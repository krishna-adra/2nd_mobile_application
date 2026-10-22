import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_sheet_header.dart';
import 'applicants_text_area.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

const String _kNotesRequired = 'Notes are required';

/// Saves the note ([notes] empty clears it); returns an error message, or null.
typedef NotesSave = Future<String?> Function(String notes);

/// Bottom sheet to write private notes on an applicant. Clear removes the
/// note, Save stores it. Stays open with the error if the call fails.
class NotesSheet extends StatefulWidget {
  const NotesSheet({
    super.key,
    required this.applicantName,
    required this.jobTitle,
    required this.initial,
    required this.onSave,
  });

  final String applicantName;
  final String jobTitle;
  final String initial;
  final NotesSave onSave;

  /// Resolves to true once the note was saved or cleared.
  static Future<bool?> show(
    BuildContext context, {
    required String applicantName,
    required String jobTitle,
    required String initial,
    required NotesSave onSave,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => NotesSheet(
        applicantName: applicantName,
        jobTitle: jobTitle,
        initial: initial,
        onSave: onSave,
      ),
    );
  }

  @override
  State<NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<NotesSheet> {
  late final TextEditingController _notes = TextEditingController(
    text: widget.initial,
  );
  String? _error;
  bool _isBusy = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit(String text) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final error = await widget.onSave(text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isBusy = false;
        _error = error;
      });
    }
  }

  void _handleClear() => _submit('');

  void _handleSave() {
    if (_notes.text.trim().isEmpty) {
      setState(() => _error = _kNotesRequired);
      return;
    }
    _submit(_notes.text);
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.jobTitle.isEmpty
        ? ''
        : ' for the ${widget.jobTitle} role';
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const JobSheetHeader(title: 'Take notes'),
              Text(
                'Notes on ${widget.applicantName}$role.',
                style: AppText.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              ApplicantsTextArea(
                controller: _notes,
                label: 'Your notes',
                requirement: FieldRequirement.required,
                hint: 'Enter your text here...',
                minLines: 6,
                maxLines: 8,
                errorText: _error,
                onChanged: (_) => setState(() => _error = null),
              ),
              const SizedBox(height: AppSpacing.md),
              SheetFooter(
                secondaryLabel: 'Clear',
                primaryLabel: 'Save',
                isBusy: _isBusy,
                onSecondary: _handleClear,
                onPrimary: _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
