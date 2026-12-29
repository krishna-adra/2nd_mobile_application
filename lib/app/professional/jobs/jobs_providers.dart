import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/professional/jobs_service.dart';
import '../../../services/professional/resume_apply_service.dart';
import '../../../services/professional/sil_service.dart';
import '../../../store/professional/job_detail_store.dart';
import '../../../store/professional/jobs_store.dart';
import '../../common/session_scoped.dart';

/// Providers for the Jobs feature (job lists and job detail/actions).
List<SingleChildWidget> jobsProviders(ApiClient api, SilService sil) {
  final service = JobsService(api, sil: sil);
  return [
    Provider<SilService>.value(value: sil),
    Provider<ResumeApplyService>(create: (_) => ResumeApplyService(api)),
    sessionScoped((_) => JobsStore(service)),
    sessionScoped(
      (context) => JobDetailStore(service, context.read<JobsStore>()),
    ),
  ];
}
