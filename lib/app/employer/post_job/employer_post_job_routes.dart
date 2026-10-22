import 'package:flutter/widgets.dart';

import '../../../store/employer/post_listings_store.dart';
import '../employer_routes.dart';
import 'post_job_screen.dart';
import 'post_listing_screen.dart';

/// Extra route names of the post-a-job wizard, next to the shared
/// [EmployerRoutes.postJob].
abstract final class PostJobRoutes {
  /// "Continue a draft" list, pushed from the start page.
  static const drafts = '/employer-post-job-drafts';

  /// "Pick a past job" list, pushed from the start page.
  static const templates = '/employer-post-job-templates';
}

/// Arguments of [EmployerRoutes.postJob]. Omit them to post a new job; pass
/// [editJobId] (or just the job id as a `String` or `int`) to edit a posted
/// job, which opens on the first form page (Previous / Next, then Review) and updates instead of posting.
class PostJobArgs {
  const PostJobArgs({this.editJobId});

  final String? editJobId;
}

String? _editIdOf(Object? args) => switch (args) {
  PostJobArgs(:final editJobId) => editJobId,
  final String id when id.isNotEmpty => id,
  final int id => '$id',
  _ => null,
};

/// Routes owned by the post-a-job wizard. The registry in
/// `employer_route_registry.dart` calls this function.
Widget? buildEmployerPostJobRoute(RouteSettings settings) =>
    switch (settings.name) {
      EmployerRoutes.postJob => PostJobScreen(
        editJobId: _editIdOf(settings.arguments),
      ),
      PostJobRoutes.drafts => const PostListingScreen(kind: ListingKind.drafts),
      PostJobRoutes.templates => const PostListingScreen(
        kind: ListingKind.templates,
      ),
      _ => null,
    };
