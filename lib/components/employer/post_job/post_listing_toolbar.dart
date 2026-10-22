import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/bare_input_decoration.dart';

const double _kControlSize = 52;

/// Search box and sort button above a saved list (boards
/// App-Emp-PostDraftList and App-Emp-PostTemplate).
class PostListingToolbar extends StatefulWidget {
  const PostListingToolbar({
    super.key,
    required this.hint,
    required this.onQueryChanged,
    required this.onSort,
  });

  final String hint;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onSort;

  @override
  State<PostListingToolbar> createState() => _PostListingToolbarState();
}

class _PostListingToolbarState extends State<PostListingToolbar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        18,
        AppSpacing.gutter,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: _kControlSize,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.field),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(AppIcons.search, color: AppColors.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: widget.onQueryChanged,
                      textInputAction: TextInputAction.search,
                      style: AppText.bodyLarge,
                      decoration: bareInputDecoration(
                        hintText: widget.hint,
                        hintStyle: AppText.bodyLarge.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Sort',
            child: Material(
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.field),
                side: const BorderSide(color: AppColors.border),
              ),
              child: InkWell(
                customBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.field),
                ),
                onTap: widget.onSort,
                child: const SizedBox(
                  width: _kControlSize,
                  height: _kControlSize,
                  child: Icon(AppIcons.sort, color: AppColors.heading),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
