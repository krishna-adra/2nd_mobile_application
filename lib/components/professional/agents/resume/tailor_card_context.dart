import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/tailor_models.dart';
import '../../../../store/professional/resume_tailor_actions.dart';

/// What the customising cards in the chat need: the actions, the static data,
/// whether this is the latest card (only it keeps its buttons) and the
/// screen-level handlers.
class TailorCardContext {
  const TailorCardContext({
    required this.tailor,
    required this.data,
    required this.isLatest,
    required this.onChooseTemplate,
    required this.onPreviewSource,
    required this.onOpenPreview,
    this.onBackToJob,
    this.onReturnJobs,
  });

  final ResumeTailorActions tailor;
  final ResumeBuilderJson data;
  final bool isLatest;

  /// "Choose Resume Template" for a customised resume card.
  final void Function(Map<String, dynamic> card) onChooseTemplate;

  /// "Preview this resume" for the original / generated resume.
  final void Function(String source, String name) onPreviewSource;

  /// Opens a CDN preview path of a customised resume.
  final void Function(String path, String title) onOpenPreview;

  /// "Apply with this Customised Resume": back to the job it was made for.
  final void Function(Map<String, dynamic> card)? onBackToJob;
  final VoidCallback? onReturnJobs;

  bool get busy => tailor.busy;
}

List<Map<String, dynamic>> cardList(Map<String, dynamic> card, String key) =>
    (card[key] is List ? card[key] as List : const [])
        .whereType<Map<String, dynamic>>()
        .toList();

/// Label for [TailorAction] buttons keyed by the backend's option key.
TailorAction? tailorActionOf(String key) => switch (key) {
  'accept' => TailorAction.accept,
  'keep' => TailorAction.keep,
  'again' => TailorAction.again,
  'change' => TailorAction.change,
  _ => null,
};

/// A white card used by every customising card.
class TailorCardFrame extends StatelessWidget {
  const TailorCardFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Container(margin: const EdgeInsets.only(top: 8), child: child);
}
