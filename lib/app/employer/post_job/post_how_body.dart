import 'package:flutter/material.dart';

import '../../../components/employer/post_job/post_option_tile.dart';
import '../../../json/employer/post_job_json.dart';
import '../../../models/employer/job_modes.dart';
import '../../../stylesheet/app_spacing.dart';

/// The three ways to start, as radio cards (board App-Emp-PostStep1).
class PostHowBody extends StatelessWidget {
  const PostHowBody({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<PostOption> options;
  final PostMode selected;
  final ValueChanged<PostMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'How would you like to post your job?',
      child: Column(
        children: [
          for (final option in options) ...[
            PostOptionTile(
              title: option.value,
              subtitle: option.subtitle,
              icon: postOptionIcon(option.icon),
              isSelected: PostMode.fromValue(option.value) == selected,
              onTap: () => onSelected(PostMode.fromValue(option.value)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
