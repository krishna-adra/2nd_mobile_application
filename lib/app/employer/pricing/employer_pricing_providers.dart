import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../json/employer/employer_pricing_json.dart';
import '../../../services/api/api_client.dart';
import '../../../services/employer/employer_pricing_service.dart';
import '../../../store/employer/employer_checkout_store.dart';
import '../../../store/employer/employer_payment_store.dart';
import '../../../store/employer/employer_pricing_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Employer Pricing (plans, checkout and subscription): the
/// static plan data and the plan and checkout stores, rebuilt on every sign-out.
List<SingleChildWidget> employerPricingProviders(ApiClient api) {
  final service = EmployerPricingService(api);
  return [
    FutureProvider<EmployerPricingJson?>(
      create: (_) => EmployerPricingJson.load(),
      initialData: null,
    ),
    sessionScoped((_) => EmployerPricingStore(service)),
    sessionScoped((_) => EmployerCheckoutStore(service)),
    sessionScoped((_) => EmployerPaymentStore(service)),
  ];
}
