import 'dart:async';

import 'package:flutter/material.dart';

import '../../../components/professional/learn/learn_tab_skeleton.dart';

import 'package:provider/provider.dart';

import '../../../components/common/layout/keep_alive_page.dart';
import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/tab_host.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/professional/learn/featured_section.dart';
import '../../../components/professional/learn/learn_actions.dart';
import '../../../components/professional/learn/learn_header.dart';
import '../../../components/professional/learn/listing_section.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/on_demand_section.dart';
import '../../../components/professional/learn/perspectives_section.dart';
import '../../../components/professional/learn/pill_chip_bar.dart';
import '../../../components/professional/learn/resources_section.dart';
import '../../../json/professional/learn_json.dart';
import '../../../models/professional/learn_section.dart';
import '../../../models/professional/learning_marketplace.dart';
import '../../../store/professional/learning_store.dart';
import '../../../store/common/user_store.dart';
import '../../../store/professional/pricing_store.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';

const Duration _kPageDuration = Duration(milliseconds: 250);

/// Learn tab: filter chips over featured, live, on-demand, resources and
/// perspectives (web: the learning page). Renders a body only; the shell
/// supplies the Scaffold.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> with TabRevisit {
  String _sectionKey = LearnSectionKey.featured;
  final PageController _pages = PageController();
  TabHostController? _host;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final host = TabHostScope.maybeOf(context);
    if (host == _host) return;
    _host?.leaveCount.removeListener(_resetToFeatured);
    _host = host?..leaveCount.addListener(_resetToFeatured);
  }

  /// Leaving the Learn tab puts it back on its first (Featured) page.
  void _resetToFeatured() {
    if (_sectionKey != LearnSectionKey.featured) {
      setState(() => _sectionKey = LearnSectionKey.featured);
    }
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_loadAll()));
  }

  /// Back on the tab: the lists load again with the skeleton.
  @override
  void onTabRevisit() => unawaited(_loadAll(isFresh: true));

  /// Pricing waits for the account summary: its country decides INR vs USD.
  Future<void> _loadAll({bool isFresh = false}) async {
    if (!mounted) return;
    final learning = context.read<LearningStore>();
    unawaited(isFresh ? learning.resetAndLoad() : learning.load());
    final users = context.read<UserStore>();
    await users.load();
    if (!mounted) return;
    final country = users.summary?.country ?? '';
    final pricing = context.read<PricingStore>();
    unawaited(
      isFresh
          ? pricing.refresh(country: country)
          : pricing.load(country: country),
    );
  }

  @override
  void dispose() {
    _host?.leaveCount.removeListener(_resetToFeatured);
    _pages.dispose();
    super.dispose();
  }

  /// Chip tap: slide to that section; the page change then updates the chip.
  void _goTo(List<LearnSection> sections, String key) {
    final index = sections.indexWhere((s) => s.key == key);
    if (index >= 0) {
      _pages.animateToPage(
        index,
        duration: _kPageDuration,
        curve: Curves.easeOut,
      );
    }
  }

  Widget _content(
    String key,
    LearningMarketplace market,
    List<LearnSection> sections,
    bool isIndian,
  ) {
    return switch (key) {
      LearnSectionKey.live =>
        market.live.isEmpty
            ? const _NothingYet(
                label: 'No live sessions are scheduled right now.',
              )
            : Padding(
                padding: AppSpacing.screenPadding,
                child: ListingSection(
                  title: 'Learn live',
                  icon: AppIcons.sensors,
                  listings: market.live,
                  isIndian: isIndian,
                  onOpen: (listing) => openListing(context, listing),
                ),
              ),
      LearnSectionKey.onDemand => OnDemandSection(
        recordings: market.recordings,
      ),
      LearnSectionKey.resources => ResourcesSection(
        resources: market.resources,
      ),
      LearnSectionKey.perspectives => PerspectivesSection(
        perspectives: market.perspectives,
      ),
      _ => FeaturedSection(
        marketplace: market,
        sections: sections,
        isIndian: isIndian,
        onSelectSection: (key) => _goTo(sections, key),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LearningStore>();
    final isIndian = context.select<PricingStore, bool>((p) => p.isIndianUser);
    final sections =
        context.watch<LearnJson?>()?.sections ?? const <LearnSection>[];
    final market = store.marketplace;

    return ColoredBox(
      color: AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const LearnHeader(),
            PillChipBar(
              labels: [for (final s in sections) s.label],
              selectedIndex: sections
                  .indexWhere((s) => s.key == _sectionKey)
                  .clamp(0, sections.length),
              onSelected: (i) => _goTo(sections, sections[i].key),
            ),
            Expanded(
              child: LoadStateView(
                loadingView: const LearnTabSkeleton(),
                isLoading:
                    store.isLoading || (market == null && store.error == null),
                hasData: market != null,
                error: store.error,
                onRetry: store.refresh,
                onRefresh: store.refresh,
                emptyTitle: 'Nothing to learn yet',
                emptyMessage: 'New sessions and resources will appear here.',
                builder: (_) => PageView.builder(
                  controller: _pages,
                  itemCount: sections.length,
                  onPageChanged: (i) {
                    setState(() => _sectionKey = sections[i].key);
                    _host?.scrollToTop();
                  },
                  itemBuilder: (_, i) => KeepAlivePage(
                    child: AppRefresh(
                      onRefresh: store.refresh,
                      failure: () => store.error,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(
                          top: AppSpacing.gutter,
                          bottom: AppSpacing.lg,
                        ),
                        children: [
                          _content(
                            sections[i].key,
                            market!,
                            sections,
                            isIndian,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NothingYet extends StatelessWidget {
  const _NothingYet({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Center(child: Text(label, textAlign: TextAlign.center)),
  );
}
