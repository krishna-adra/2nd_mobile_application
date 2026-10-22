import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/lazy_tab_stack.dart';
import '../../../components/common/nav/floating_bottom_nav.dart';
import '../../../components/employer/nav/employer_account_drawer.dart';
import '../../../components/professional/agents/navi_fab.dart';
import '../../../models/employer/employer_plan.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../employer_routes.dart';
import 'employer_tabs.dart';

/// Wide enough for the longest label, "Applicants" (about 58px at 11px bold).
const double _kNavItemWidth = 60;

/// Signed-in employer frame: four tabs kept alive, the floating bottom
/// navigation, the Navi button and the account drawer. Like the professional
/// shell, tab bodies have no Scaffold of their own. While the plan payment is
/// incomplete the pricing page opens over it (web: header redirect).
class EmployerShell extends StatefulWidget {
  const EmployerShell({super.key});

  @override
  State<EmployerShell> createState() => _EmployerShellState();
}

class _EmployerShellState extends State<EmployerShell> {
  bool _pricingShown = false;
  final LazyTabsController _tabs = LazyTabsController(
    EmployerTab.values.length,
  );
  late final EmployerNavStore _nav = context.read<EmployerNavStore>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<UserStore>().load());
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _handleSelected(int i) {
    if (i == _nav.tab.index) {
      _tabs.retap(i);
    } else {
      _nav.select(EmployerTab.values[i]);
    }
  }

  void _showPricingWhenUnpaid(String? paymentStatus) {
    if (_pricingShown ||
        paymentStatus == null ||
        !isEmployerPaymentIncomplete(paymentStatus)) {
      return;
    }
    _pricingShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(Navigator.pushNamed(context, EmployerRoutes.pricing));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _showPricingWhenUnpaid(
      context.select<UserStore, String?>((user) => user.summary?.paymentStatus),
    );
    return Scaffold(
      drawer: const EmployerAccountDrawer(),
      body: LazyTabStack(
        controller: _tabs,
        listenable: _nav,
        currentIndex: () => _nav.tab.index,
        tabs: [for (final tab in EmployerTab.values) employerTabs[tab]!],
      ),
      floatingActionButton: const Padding(
        padding: EdgeInsets.only(right: AppSpacing.xxs),
        child: NaviFab(route: EmployerRoutes.navi),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _nav,
        builder: (_, _) => FloatingBottomNav(
          selectedIndex: _nav.tab.index,
          onSelected: _handleSelected,
          destinations: employerDestinations,
          itemWidth: _kNavItemWidth,
        ),
      ),
    );
  }
}
