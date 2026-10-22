import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/offline/network_error.dart';
import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/cards/card_sliver_list.dart';
import '../../../components/common/skeleton/notifications_skeleton.dart';
import '../../../components/employer/home/home_notice_banner.dart';
import '../../../components/employer/notifications/employer_notification_tile.dart';
import '../../../components/employer/notifications/employer_notifications_empty.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../models/professional/notification_item.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_notifications_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../common/offline/offline_view.dart';

const String _kSwipeHint = 'Swipe left on a notification to dismiss it.';

/// The employer's notifications (boards App-Emp-Notifications and
/// -NotificationsEmpty): one card of rows, swipe or tap to dismiss, and
/// "Clear all" (web: delete with an empty id).
class EmployerNotificationsScreen extends StatefulWidget {
  const EmployerNotificationsScreen({super.key});

  @override
  State<EmployerNotificationsScreen> createState() =>
      _EmployerNotificationsScreenState();
}

class _EmployerNotificationsScreenState
    extends State<EmployerNotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EmployerNotificationsStore>().resetAndLoad();
    });
  }

  Future<void> _dismiss(NotificationItem item) async {
    final error = await context.read<EmployerNotificationsStore>().delete(item);
    if (error != null && mounted) showToast(context, error);
  }

  Future<void> _clearAll() async {
    final error = await context.read<EmployerNotificationsStore>().deleteAll();
    if (error != null && mounted) showToast(context, error);
  }

  Widget _body(EmployerNotificationsStore store) {
    if (store.isOffline && store.items.isEmpty) {
      return RefreshableState(
        onRefresh: store.load,
        child: OfflineView(onRetry: store.load),
      );
    }
    if (store.isLoading && store.items.isEmpty) {
      return const NotificationsSkeleton();
    }
    final error = store.error;
    if (error != null && store.items.isEmpty) {
      return RefreshableState(
        onRefresh: store.load,
        child: LoadErrorView(message: error, onRetry: store.load),
      );
    }
    if (store.items.isEmpty) {
      return RefreshableState(
        onRefresh: store.load,
        failure: () => store.error,
        child: const EmployerNotificationsEmpty(),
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
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    child: HomeNoticeBanner(
                      text: _kSwipeHint,
                      icon: AppIcons.swipeLeft,
                      isWarning: false,
                    ),
                  ),
                ),
                CardSliverList(
                  itemCount: store.items.length,
                  itemBuilder: (_, i) => EmployerNotificationTile(
                    item: store.items[i],
                    onDismiss: () => _dismiss(store.items[i]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerNotificationsStore>();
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
          Expanded(child: _body(store)),
        ],
      ),
    );
  }
}
