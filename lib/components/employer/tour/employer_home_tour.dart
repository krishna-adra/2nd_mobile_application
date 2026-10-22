import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../json/employer/employer_tour_json.dart';
import '../../../json/professional/tour_json.dart';
import '../../../store/employer/employer_home_store.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../professional/tour/tour_gate.dart';
import '../../professional/tour/tour_tab_visibility.dart';

bool _hasHomeData(EmployerHomeStore store) =>
    store.dashboard != null && !store.isLoading;

/// The employer Home tour (web `employer_json.home_joy_ride_steps`). A
/// dashboard the API answers with error_code 200 (first visit) raises the home
/// and pool tour flags, like the web's `handle_get_home_page_data`; the tour
/// then runs once and ends for good on Finish or Skip.
class EmployerHomeTour extends StatelessWidget {
  const EmployerHomeTour({super.key});

  void _raiseFlags(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.read<TourStore?>()?.markEmployerFirstVisit();
    });
  }

  void _handleFinish(BuildContext context) =>
      context.read<TourStore?>()?.clearHome();

  @override
  Widget build(BuildContext context) {
    final isFirstVisit = context.select<EmployerHomeStore?, bool>(
      (store) => store?.dashboard?.isFirstVisit ?? false,
    );
    if (isFirstVisit) _raiseFlags(context);
    final steps = context.select<EmployerTourJson?, List<TourStep>>(
      (json) => json?.home ?? const [],
    );
    return TourGate<EmployerHomeStore>(
      flag: kShowHomeTourKey,
      isShowing: employerTabShowing(EmployerTab.home),
      hasData: _hasHomeData,
      steps: steps,
      onFinish: () => _handleFinish(context),
    );
  }
}
