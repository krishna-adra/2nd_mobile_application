import 'package:flutter/widgets.dart';

import '../../../models/professional/job.dart';
import 'job_complete_profile_screen.dart';
import 'job_detail_args.dart';
import 'job_detail_screen.dart';

/// Route names owned by the Jobs feature.
abstract final class JobsRoutes {
  /// Job detail. Arguments: a [JobDetailArgs] (id, source tab, seed), or a bare job id (`int`)
  /// or [Job] when there is no source list (Home, Scout, links).
  static const detail = '/job-detail';

  /// Shown instead of applying when the profile is not complete enough.
  /// Arguments: the [Job] being applied for.
  static const completeProfile = '/job-complete-profile';
}

/// Detail routes owned by the Jobs feature.
/// Returns null when [settings] is not a Jobs route.
Widget? buildJobsRoute(RouteSettings settings) {
  final args = settings.arguments;
  return switch (settings.name) {
    JobsRoutes.detail when args is JobDetailArgs => JobDetailScreen(
      jobId: args.id,
      seed: args.seed,
      source: args.source,
    ),
    JobsRoutes.detail when args is Job => JobDetailScreen(
      jobId: args.id,
      seed: args,
    ),
    JobsRoutes.detail when args is int => JobDetailScreen(jobId: args),
    JobsRoutes.completeProfile when args is Job => JobCompleteProfileScreen(
      job: args,
    ),
    _ => null,
  };
}
