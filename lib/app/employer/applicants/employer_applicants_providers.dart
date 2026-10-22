import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/employer/applicant_outreach_service.dart';
import '../../../services/employer/applicants_service.dart';
import '../../../store/employer/applicant_detail_store.dart';
import '../../../store/employer/applicants_store.dart';
import '../../../store/employer/best_fit_store.dart';
import '../../../store/employer/invited_applicants_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Employer Applicants (applicants, best-fit, invited, applicant detail).
List<SingleChildWidget> employerApplicantsProviders(ApiClient api) {
  final service = ApplicantsService(api);
  final outreach = ApplicantOutreachService(api);
  return [
    sessionScoped((_) => ApplicantsStore(service)),
    sessionScoped(
      (context) => ApplicantDetailStore(
        service,
        outreach,
        context.read<ApplicantsStore>(),
      ),
    ),
    sessionScoped((_) => InvitedApplicantsStore(outreach)),
    sessionScoped((_) => BestFitStore(outreach)),
  ];
}
