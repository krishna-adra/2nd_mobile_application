import 'package:flutter/material.dart';

import '../../../app/professional/learn/learn_routes.dart';
import '../../../app/professional/learn/video_player_screen.dart';
import '../../../models/professional/learning_listing.dart';
import '../../../models/professional/learning_post.dart';
import '../../../models/professional/learning_resource.dart';
import '../../../utils/external_link.dart';
import 'remote_image.dart';

/// Opens the detail page of a marketplace [listing].
void openListing(BuildContext context, LearningListing listing) =>
    Navigator.pushNamed(context, LearnRoutes.eventDetail, arguments: listing);

/// Plays a recording in the in-app player (web: the `on_demand_video` modal).
Future<void> playVideo(BuildContext context, LearningPost post) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            VideoPlayerScreen(title: post.title, url: post.videoUrl),
      ),
    );

/// Perspective articles open in the browser (web: `window.open(share_url)`).
Future<void> readArticle(BuildContext context, LearningPost post) => openUrl(
  context,
  post.articleUrl,
  failureMessage: 'This article could not be opened.',
);

/// Address of a resource's downloadable file or sign-up page.
String resourceLink(LearningResource resource) {
  if (resource.hasPdf) {
    return '$kCdnBaseUrl${resource.attachedFile.replaceFirst(RegExp(r'^/+'), '')}';
  }
  return resource.url;
}
