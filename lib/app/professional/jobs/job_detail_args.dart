import '../../../models/professional/job.dart';
import '../../../store/professional/jobs_store.dart';

/// Arguments of [JobsRoutes.detail]: the job [id], the list [source] it was
/// opened from (null for Home, Scout and links) and the card's [seed]. Like
/// the web's `page_from`, only [JobsTab.recommended] turns on the "why
/// recommended" section and the Not interested action.
class JobDetailArgs {
  const JobDetailArgs({required this.id, this.source, this.seed});

  final int id;
  final JobsTab? source;
  final Job? seed;
}
