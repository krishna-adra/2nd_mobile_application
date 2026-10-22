import 'package:provider/single_child_widget.dart';

import '../../services/api/api_client.dart';
import 'applicants/employer_applicants_providers.dart';
import 'auth/employer_auth_providers.dart';
import 'help/employer_help_providers.dart';
import 'home/employer_home_providers.dart';
import 'notifications/employer_notifications_providers.dart';
import 'pool/employer_pool_providers.dart';
import 'post_job/employer_post_job_providers.dart';
import 'pricing/employer_pricing_providers.dart';
import 'profile/employer_profile_providers.dart';
import 'shell/employer_shell_providers.dart';

/// Every employer provider, one list per area. Each agent edits only its own
/// `employer_<area>_providers.dart`; this file is complete.
List<SingleChildWidget> employerProviders(ApiClient api) => [
  ...employerShellProviders(),
  ...employerAuthProviders(api),
  ...employerHomeProviders(api),
  ...employerPostJobProviders(api),
  ...employerApplicantsProviders(api),
  ...employerPoolProviders(api),
  ...employerProfileProviders(api),
  ...employerPricingProviders(api),
  ...employerHelpProviders(api),
  ...employerNotificationsProviders(api),
];
