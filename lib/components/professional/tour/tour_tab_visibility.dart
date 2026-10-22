import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../store/common/nav_store.dart';
import '../../../store/employer/employer_nav_store.dart';

/// `TourGate.isShowing` for a professional bottom tab.
bool Function(BuildContext) professionalTabShowing(MainTab tab) =>
    (context) =>
        context.select<NavStore?, bool>((nav) => nav != null && nav.tab == tab);

/// `TourGate.isShowing` for an employer bottom tab.
bool Function(BuildContext) employerTabShowing(EmployerTab tab) =>
    (context) => context.select<EmployerNavStore?, bool>(
      (nav) => nav != null && nav.tab == tab,
    );
