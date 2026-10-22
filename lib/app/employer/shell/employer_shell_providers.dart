import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../json/employer/employer_tour_json.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../common/session_scoped.dart';

/// Providers for what the employer shell owns: the selected tab, rebuilt on
/// every sign-out, and the guided-tour steps (empty until the asset loads).
List<SingleChildWidget> employerShellProviders() => [
  sessionScoped((_) => EmployerNavStore()),
  FutureProvider<EmployerTourJson>(
    create: (_) => EmployerTourJson.load(),
    initialData: EmployerTourJson.empty,
  ),
];
