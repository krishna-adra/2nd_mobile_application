import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../json/employer/employer_tour_json.dart';
import '../../../json/professional/tour_json.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../store/employer/employer_pool_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../professional/tour/tour_gate.dart';
import '../../professional/tour/tour_tab_visibility.dart';

bool _hasPoolCards(EmployerPoolStore store) =>
    store.hasLoaded && !store.isLoading && store.professionals.isNotEmpty;

/// The talent pool tour (web `employer_json.pool_joy_ride_steps`), shown the
/// first time the Pool tab has profiles after the home tour flag round raised
/// `show_pool_joy_ride`.
class EmployerPoolTour extends StatelessWidget {
  const EmployerPoolTour({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = context.select<EmployerTourJson?, List<TourStep>>(
      (json) => json?.pool ?? const [],
    );
    return TourGate<EmployerPoolStore>(
      flag: kShowPoolTourKey,
      isShowing: employerTabShowing(EmployerTab.pool),
      hasData: _hasPoolCards,
      steps: steps,
      onFinish: () => context.read<TourStore?>()?.clearPool(),
    );
  }
}
