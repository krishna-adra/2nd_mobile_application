import 'package:flutter/material.dart';

import '../../../common/fields/field_requirement.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../../utils/job_html_codec.dart';
import '../../../../utils/toast.dart';
import '../../../../validate/employer/create_job_validator.dart';
import '../post_error_text.dart';
import '../post_field_label.dart';
import 'editor_toolbar.dart';
import 'link_dialog.dart';
import 'rich_text_controller.dart';
import '../../../common/fields/bare_input_decoration.dart';

const double _kEditorMinHeight = 300;
const String _kSelectTextFirst = 'Select some text first, then add the link.';

/// The job-description editor (web: Quill): a formatting toolbar over a
/// multi-line field. [onChanged] receives the HTML the backend stores.
class JobDescriptionEditor extends StatefulWidget {
  const JobDescriptionEditor({
    super.key,
    required this.initialHtml,
    required this.onChanged,
    this.errorText,
  });

  final String initialHtml;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  State<JobDescriptionEditor> createState() => _JobDescriptionEditorState();
}

class _JobDescriptionEditorState extends State<JobDescriptionEditor> {
  late final RichTextController _controller = RichTextController(
    lines: parseJobHtml(widget.initialHtml),
  );
  final FocusNode _focus = FocusNode();
  late String _html = linesToHtml(_controller.toLines());
  late int _length = plainTextLength(widget.initialHtml);

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _controller.addListener(_syncHtml);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Reports the HTML whenever text or styling changed (bold on a selection
  /// changes no text, so the field's own onChanged would miss it).
  void _syncHtml() {
    final html = linesToHtml(_controller.toLines());
    if (html == _html) return;
    _html = html;
    setState(() => _length = plainTextLength(html));
    widget.onChanged(html);
  }

  Future<void> _handleLink() async {
    if (!_controller.hasRangeSelection) {
      showToast(context, _kSelectTextFirst);
      return;
    }
    final choice = await showLinkDialog(
      context,
      current: _controller.linkAtSelection,
    );
    if (choice == null) return;
    _controller.setLink(choice.remove ? null : choice.href);
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? AppColors.error
        : (_focus.hasFocus ? AppColors.primary : AppColors.border);
    final style = AppText.bodyLarge.copyWith(
      color: AppColors.heading,
      height: 1.55,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PostFieldLabel(
          label: 'Job description',
          requirement: FieldRequirement.required,
          hint: 'Min 250 - Max 10,000 characters',
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(
              color: borderColor,
              width: hasError || _focus.hasFocus ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorToolbar(controller: _controller, onLink: _handleLink),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _kEditorMinHeight),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    minLines: 10,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: style,
                    decoration: bareInputDecoration(
                      hintText: 'Describe the role, what the person will do and what you look for',
                      hintStyle: style.copyWith(color: AppColors.faint),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '$_length characters · minimum 250',
            style: AppText.bodySmall.copyWith(color: AppColors.subtle),
          ),
        ),
        if (hasError) PostErrorText(widget.errorText!),
      ],
    );
  }
}
