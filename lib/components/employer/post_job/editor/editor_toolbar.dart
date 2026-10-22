import 'package:flutter/material.dart';

import '../../../../models/employer/rich_line.dart';
import '../../../../public/app_icons.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import 'rich_text_controller.dart';

const double _kButtonWidth = 42;
const double _kButtonHeight = 44;

/// Formatting row above the job-description field: heading, bold, italic,
/// underline, bulleted and numbered lists, and link.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.controller,
    required this.onLink,
  });

  final RichTextController controller;
  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => Row(
          children: [
            _ToolButton(
              icon: AppIcons.postHeading,
              label: 'Heading',
              onTap: controller.toggleHeading,
            ),
            _ToolButton(
              icon: AppIcons.postBold,
              label: 'Bold',
              isOn: controller.isActive(kBoldFlag),
              onTap: () => controller.toggle(kBoldFlag),
            ),
            _ToolButton(
              icon: AppIcons.postItalic,
              label: 'Italic',
              isOn: controller.isActive(kItalicFlag),
              onTap: () => controller.toggle(kItalicFlag),
            ),
            _ToolButton(
              icon: AppIcons.postUnderline,
              label: 'Underline',
              isOn: controller.isActive(kUnderlineFlag),
              onTap: () => controller.toggle(kUnderlineFlag),
            ),
            _ToolButton(
              icon: AppIcons.postBulleted,
              label: 'Bulleted list',
              onTap: () => controller.toggleList(LineKind.bullet),
            ),
            _ToolButton(
              icon: AppIcons.postNumbered,
              label: 'Numbered list',
              onTap: () => controller.toggleList(LineKind.numbered),
            ),
            _ToolButton(
              icon: AppIcons.link,
              label: 'Link',
              isOn: controller.linkAtSelection != null,
              onTap: onLink,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isOn = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isOn,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isOn ? AppColors.primaryTint : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.field),
          canRequestFocus: false,
          onTap: onTap,
          child: SizedBox(
            width: _kButtonWidth,
            height: _kButtonHeight,
            child: Icon(
              icon,
              size: 22,
              color: isOn ? AppColors.primaryDark : AppColors.heading,
            ),
          ),
        ),
      ),
    );
  }
}
