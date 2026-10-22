import 'package:flutter/material.dart';

import '../../common/layout/app_refresh.dart';
import '../../../models/employer/pool_professional.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/tour/tour_keys.dart';
import 'pool_card.dart';
import 'pool_list_footer.dart';

/// Space under the last card so the floating bottom bar and the Navi button
/// never cover the last card or the list footer.
const double _kBottomClearance = 112;

/// "Showing 10 of 195 profiles" (board App-Emp-Pool): [shown] is how many are
/// loaded so far.
String poolResultSummary({required int shown, required int total}) =>
    total == 0 ? 'Showing 0 of 0 profiles' : 'Showing $shown of $total profiles';

/// The pool cards with the result line above and a loading / retry footer
/// below. Pull down to refresh; the screen loads the next page near the end.
/// Cards are built lazily and kept per professional, so a page arriving or the
/// footer changing only builds the new cards.
class PoolResultsList extends StatefulWidget {
  const PoolResultsList({
    super.key,
    required this.controller,
    required this.professionals,
    required this.total,
    required this.isLoadingMore,
    required this.loadMoreError,
    required this.onView,
    required this.onInvite,
    required this.onShare,
    required this.onRefresh,
    required this.onRetryMore,
    this.refreshFailure,
  });

  final ScrollController controller;
  final List<PoolProfessional> professionals;
  final int total;
  final bool isLoadingMore;
  final String? loadMoreError;
  final ValueChanged<PoolProfessional> onView;
  final ValueChanged<PoolProfessional> onInvite;
  final ValueChanged<PoolProfessional> onShare;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetryMore;

  /// Read after a pull-to-refresh; a message is toasted and the list stays.
  final String? Function()? refreshFailure;

  @override
  State<PoolResultsList> createState() => _PoolResultsListState();
}

class _PoolResultsListState extends State<PoolResultsList> {
  final Expando<Widget> _rows = Expando<Widget>();

  Widget _card(PoolProfessional professional, {bool isTourTarget = false}) =>
      PoolCard(
        key: isTourTarget ? TourKeys.poolCard : null,
        inviteKey: isTourTarget ? TourKeys.poolInvite : null,
        professional: professional,
        onView: () => widget.onView(professional),
        onInvite: () => widget.onInvite(professional),
        onShare: () => widget.onShare(professional),
      );

  /// Rows are cached per professional; the first one is built fresh because
  /// the guided tour's global keys can sit on one card only.
  Widget _row(PoolProfessional professional, {bool isFirst = false}) {
    if (isFirst) {
      return Padding(
        key: ValueKey(professional.professionalId),
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _card(professional, isTourTarget: true),
      );
    }
    return _rows[professional] ??= Padding(
      key: ValueKey(professional.professionalId),
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: _card(professional),
    );
  }

  @override
  Widget build(BuildContext context) {
    final professionals = widget.professionals;
    return AppRefresh(
      onRefresh: widget.onRefresh,
      failure: widget.refreshFailure,
      child: ListView.builder(
        controller: widget.controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, _kBottomClearance),
        itemCount: professionals.length + 2,
        itemBuilder: (_, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 10),
              child: Text(
                poolResultSummary(shown: professionals.length, total: widget.total),
                style: AppText.labelLarge.copyWith(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            );
          }
          if (i == professionals.length + 1) {
            return PoolListFooter(
              isLoading: widget.isLoadingMore,
              error: widget.loadMoreError,
              onRetry: widget.onRetryMore,
            );
          }
          return _row(professionals[i - 1], isFirst: i == 1);
        },
      ),
    );
  }
}
