import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/profile/profile_refresh.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../components/professional/profile/confirm_delete.dart';
import '../../../components/professional/profile/header_action_button.dart';
import '../../../components/professional/profile/level_entry_sheet.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/profile_entry_tile.dart';
import '../../../components/professional/profile/profile_sheet.dart';
import '../../../models/professional/profile_entries.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/toast.dart';

/// List page for entries that have a name and a level (skills, languages):
/// add, edit and delete. [entries] and the callbacks come from the wrapper.
class LevelEntriesScreen extends StatelessWidget {
  const LevelEntriesScreen({
    super.key,
    required this.title,
    required this.spec,
    required this.entries,
    required this.save,
    required this.remove,
    required this.busyKey,
  });

  final String title;
  final LevelEntrySpec spec;
  final List<LevelEntry> entries;
  final Future<String?> Function(
    ProfileStore store,
    String name,
    String level,
    LevelEntry? existing,
  )
  save;
  final Future<String?> Function(ProfileStore store, LevelEntry entry) remove;

  /// Busy key of an entry's delete in [ProfileStore.isBusy].
  final String Function(int id) busyKey;

  Future<void> _openSheet(BuildContext context, {LevelEntry? entry}) {
    final store = context.read<ProfileStore>();
    return ProfileSheet.show<void>(
      context,
      (_) => LevelEntrySheet(
        spec: spec,
        entry: entry,
        save: (name, level, existing) => save(store, name, level, existing),
      ),
    );
  }

  Future<void> _delete(BuildContext context, LevelEntry entry) async {
    final store = context.read<ProfileStore>();
    if (!await confirmDelete(context, what: spec.noun) || !context.mounted) {
      return;
    }
    final error = await remove(store, entry);
    if (error != null && context.mounted) showToast(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileStore>();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: title,
            actions: [
              HeaderActionButton(
                icon: AppIcons.add,
                label: 'Add ${spec.noun}',
                filled: true,
                onPressed: () => _openSheet(context),
              ),
            ],
          ),
          Expanded(
            child: entries.isEmpty
                ? ProfileRefresh(
                    isStatic: true,
                    child: Center(
                      child: EmptyState(
                        image: AppImages.noData,
                        title: 'No ${title.toLowerCase()} yet',
                        message:
                            'Add your ${title.toLowerCase()} to help employers find you.',
                        actionLabel: 'Add ${spec.noun}',
                        onAction: () => _openSheet(context),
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
                      itemCount: entries.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, i) => ProfileEntryTile(
                        title: entries[i].name,
                        subtitle: entries[i].level,
                        onEdit: () => _openSheet(context, entry: entries[i]),
                        isDeleting: store.isBusy(busyKey(entries[i].id)),
                        onDelete: () => _delete(context, entries[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
