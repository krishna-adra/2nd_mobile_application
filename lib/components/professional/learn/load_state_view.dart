import 'package:flutter/material.dart';

import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/layout/empty_state.dart';
import '../../common/layout/refreshable_state.dart';
import '../../common/skeleton/card_list_skeleton.dart';

/// Shared loading / error-with-retry / empty / content switch for list screens.
class LoadStateView extends StatelessWidget {
  const LoadStateView({
    super.key,
    required this.isLoading,
    required this.hasData,
    required this.error,
    required this.onRetry,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.builder,
    this.loadingView = const CardListSkeleton(),
    this.onRefresh,
  });

  final bool isLoading;
  final bool hasData;
  final String? error;
  final VoidCallback onRetry;
  final String emptyTitle;
  final String emptyMessage;
  final WidgetBuilder builder;

  /// Skeleton shown while the first load runs; defaults to a card list.
  final Widget loadingView;

  /// Makes the error and empty views pull-to-refresh; the content built by
  /// [builder] brings its own `AppRefresh`.
  final Future<void> Function()? onRefresh;

  Widget _refreshable(Widget child) => onRefresh == null
      ? child
      : RefreshableState(onRefresh: onRefresh!, child: child);

  @override
  Widget build(BuildContext context) {
    if (isLoading && !hasData) {
      return loadingView;
    }
    if (error != null && !hasData) {
      return _refreshable(
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            child: EmptyState(
              image: AppImages.noData,
              title: 'Could not load',
              message: error!,
              actionLabel: 'Try again',
              onAction: onRetry,
              imageHeight: 140,
            ),
          ),
        ),
      );
    }
    if (!hasData) {
      return _refreshable(
        Center(
          child: SingleChildScrollView(
            child: EmptyState(
              image: AppImages.noData,
              title: emptyTitle,
              message: emptyMessage,
              imageHeight: 140,
            ),
          ),
        ),
      );
    }
    return ColoredBox(color: AppColors.bg, child: builder(context));
  }
}
