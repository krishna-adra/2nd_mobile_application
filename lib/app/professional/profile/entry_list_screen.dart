import 'package:flutter/material.dart';

import '../../../components/professional/profile/profile_refresh.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../components/professional/profile/confirm_delete.dart';
import '../../../components/professional/profile/header_action_button.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/profile_entry_tile.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/toast.dart';

/// One row of an [EntryListScreen].
typedef EntryItem = ({String title, String subtitle});

/// List page with add, edit and delete for simple titled entries (social
/// links, additional info). The wrapper supplies the sheet and the delete call.
class EntryListScreen extends StatelessWidget {
  const EntryListScreen({
    super.key,
    required this.title,
    required this.noun,
    required this.emptyMessage,
    required this.items,
    required this.onOpenSheet,
    required this.onDelete,
    this.isDeleting,
  });

  final String title;

  /// Singular name used in buttons and the delete prompt ("link", "entry").
  final String noun;
  final String emptyMessage;
  final List<EntryItem> items;

  /// Opens the add sheet ([index] null) or the edit sheet for that row.
  final Future<void> Function(int? index) onOpenSheet;

  /// Deletes a row; resolves to an error message or null.
  final Future<String?> Function(int index) onDelete;

  /// Whether the row at that index has a delete running (spinner on its icon).
  final bool Function(int index)? isDeleting;

  Future<void> _delete(BuildContext context, int index) async {
    if (!await confirmDelete(context, what: noun) || !context.mounted) return;
    final error = await onDelete(index);
    if (error != null && context.mounted) showToast(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: title,
            actions: [
              HeaderActionButton(
                icon: AppIcons.add,
                label: 'Add $noun',
                filled: true,
                onPressed: () => onOpenSheet(null),
              ),
            ],
          ),
          Expanded(
            child: items.isEmpty
                ? ProfileRefresh(
                    isStatic: true,
                    child: Center(
                      child: EmptyState(
                        image: AppImages.noData,
                        title: 'Nothing here yet',
                        message: emptyMessage,
                        actionLabel: 'Add $noun',
                        onAction: () => onOpenSheet(null),
                      ),
                    ),
                  )
                : ProfileRefresh(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.gutter,
                        AppSpacing.gutter,
                        AppSpacing.xl,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, i) => ProfileEntryTile(
                        title: items[i].title,
                        subtitle: items[i].subtitle,
                        onEdit: () => onOpenSheet(i),
                        isDeleting: isDeleting?.call(i) ?? false,
                        onDelete: () => _delete(context, i),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
