import 'package:flutter/material.dart';

import '../../../app/professional/learn/video_player_screen.dart';
import '../../../models/professional/event_media.dart';
import '../../../services/common/document_loader.dart';
import '../../../utils/download_trigger.dart';
import '../../employer/applicants/document_viewer_screen.dart';

const String kMediaLibraryTitle = 'Media Library';

/// The in-app viewer for [item]: the video player for videos (YouTube, files;
/// other hosts offer the browser), the document viewer for images and files.
Widget buildEventMediaViewer(
  EventMediaItem item, {
  DocumentLoader loader = const HttpDocumentLoader(),
}) {
  if (item.kind == EventMediaKind.video) {
    return VideoPlayerScreen(
      title: item.name,
      url: item.url,
      headerTitle: kMediaLibraryTitle,
    );
  }
  return DocumentViewerScreen(title: item.name, url: item.url, loader: loader);
}

/// Pushes the viewer for [item]; documents (attachments) download in the app.
Future<void> openEventMedia(BuildContext context, EventMediaItem item) {
  if (item.kind == EventMediaKind.document) {
    return runUrlDownload(context, item.url, fileName: item.name);
  }
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => buildEventMediaViewer(item)));
}
