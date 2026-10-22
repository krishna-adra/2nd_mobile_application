import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/skeleton/notifications_skeleton.dart';

import '../../../components/common/cards/card_sliver_list.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/section_label.dart';
import '../../../models/professional/notification_item.dart';
import '../../../store/professional/notifications_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../common/offline/network_error.dart';
import '../../common/offline/offline_view.dart';
import 'notification_tile.dart';
import 'notifications_empty_view.dart';

final RegExp _daysAgo = RegExp(r'(\d+)\s+days?');
const int _kDaysInWeek = 7;
const List<String> _olderUnits = ['week', 'month', 'year'];

const String _kSwipeHint = 'Swipe left on a notification to dismiss it.';

enum _Group { today, thisWeek, earlier }

/// Groups by the backend's relative time ("2 hours ago", "3 days ago").
_Group _groupOf(String relativeTime) {
  final days = _daysAgo.firstMatch(relativeTime);
  if (days != null) {
    return int.parse(days.group(1)!) < _kDaysInWeek
        ? _Group.thisWeek
        : _Group.earlier;
  }
  final isOlder = _olderUnits.any(relativeTime.contains);
  return isOlder ? _Group.earlier : _Group.today;
}

const Map<_Group, String> _groupTitles = {
  _Group.today: 'Today',
  _Group.thisWeek: 'This week',
  _Group.earlier: 'Earlier',
};

/// Notifications page: grouped list, swipe to delete, "Clear all" (web "All").
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _rollbacks = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<NotificationsStore>().resetAndLoad(),
    );
  }

  Future<void> _delete(NotificationItem item) async {
    final error = await context.read<NotificationsStore>().delete(item);
    if (error == null || !mounted) return;
    // A rolled-back row gets a fresh tile, so a swipe that was already
    // completed cannot leave a dismissed Dismissible in the tree.
    setState(() => _rollbacks++);
    showToast(context, error);
  }

  Future<void> _clearAll() async {
    final error = await context.read<NotificationsStore>().deleteAll();
    if (error != null && mounted) showToast(context, error);
  }

  Widget _body(NotificationsStore store) {
    if (store.isOffline && store.items.isEmpty) {
      return RefreshableState(
        onRefresh: store.load,
        child: OfflineView(onRetry: store.load),
      );
    }
    if (store.isLoading && store.items.isEmpty) {
      return const NotificationsSkeleton();
    }
    if (store.error != null && store.items.isEmpty) {
      return RefreshableState(
        onRefresh: store.load,
        child: LoadErrorView(message: store.error!, onRetry: store.load),
      );
    }
    if (store.items.isEmpty) {
      return RefreshableState(
        onRefresh: store.load,
        failure: () => store.error,
        child: const NotificationsEmptyView(),
      );
    }
    return AppRefresh(
      onRefresh: store.load,
      failure: () => store.error ?? (store.isOffline ? kOfflineMessage : null),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              AppSpacing.xl,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                for (final group in _Group.values)
                  ..._section(group, store.items),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _section(_Group group, List<NotificationItem> items) {
    final inGroup = items
        .where((n) => _groupOf(n.relativeTime) == group)
        .toList();
    if (inGroup.isEmpty) return const [];
    return [
      SliverToBoxAdapter(child: SectionLabel(_groupTitles[group]!)),
      CardSliverList(
        itemCount: inGroup.length,
        itemBuilder: (_, i) => NotificationTile(
          key: ValueKey('${inGroup[i].id}-$_rollbacks'),
          item: inGroup[i],
          onDelete: () => _delete(inGroup[i]),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NotificationsStore>();
    final hasItems = store.items.isNotEmpty && !store.isOffline;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: 'Notifications',
            actions: [
              if (hasItems)
                TextButton(
                  onPressed: _clearAll,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                  ),
                  child: Text(
                    'Clear all',
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
          if (hasItems)
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.sm,
                AppSpacing.gutter,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(_kSwipeHint, style: AppText.bodySmall),
              ),
            ),
          Expanded(child: _body(store)),
        ],
      ),
    );
  }
}
