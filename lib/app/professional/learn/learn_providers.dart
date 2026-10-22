import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../json/professional/learn_json.dart';
import '../../../json/professional/pricing_json.dart';
import '../../../services/api/api_client.dart';
import '../../../services/professional/help_service.dart';
import '../../../services/professional/learning_service.dart';
import '../../../services/professional/pricing_service.dart';
import '../../../store/professional/help_store.dart';
import '../../../store/professional/learning_store.dart';
import '../../../store/professional/on_demand_store.dart';
import '../../../store/professional/pricing_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Learn, Community, Pricing and Help.
List<SingleChildWidget> learnProviders(ApiClient api) => [
  Provider<LearningService>.value(value: LearningService(api)),
  FutureProvider<LearnJson?>(
    create: (_) => LearnJson.load(),
    initialData: null,
  ),
  FutureProvider<PricingJson?>(
    create: (_) => PricingJson.load(),
    initialData: null,
  ),
  sessionScoped((context) => LearningStore(context.read<LearningService>())),
  sessionScoped((context) => OnDemandStore(context.read<LearningService>())),
  sessionScoped((_) => PricingStore(PricingService(api))),
  sessionScoped((_) => HelpStore(HelpService(api))),
];
