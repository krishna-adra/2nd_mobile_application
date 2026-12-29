import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models/professional/learning_resource.dart';
import '../../../stylesheet/app_spacing.dart';
import 'article_card.dart';
import 'learn_actions.dart';
import '../../../services/professional/learning_service.dart';

import 'package:provider/provider.dart';

import '../../../utils/download_trigger.dart';
import '../../../utils/external_link.dart';
import 'resource_details_sheet.dart';

/// Resource guides and tools. PDFs download in the app; sign-up links go to the browser; the
/// rest open a sheet with the full description (web: "Read more" modal).
class ResourcesSection extends StatelessWidget {
  const ResourcesSection({super.key, required this.resources});

  final List<LearningResource> resources;

  String _actionLabel(LearningResource resource) {
    if (resource.hasPdf) return 'Download';
    return resource.url.isNotEmpty ? 'Open' : 'Read more';
  }

  void _handleTap(BuildContext context, LearningResource resource) {
    final link = resourceLink(resource);
    if (link.isEmpty) {
      // Web: opening the detail counts a view; a failed count is ignored.
      unawaited(context.read<LearningService>().countResourceView(resource.id));
      showResourceDetails(context, resource);
    } else {
      openUrl(
        context,
        link,
        failureMessage: 'This resource could not be opened.',
      );
    }
  }

  Widget _card(
    LearningResource resource, {
    required String label,
    required VoidCallback onTap,
  }) => ArticleCard(
    title: resource.title,
    summary: resource.description,
    image: resource.image,
    meta: resource.company,
    actionLabel: label,
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          for (final resource in resources) ...[
            if (resource.hasPdf)
              DownloadTrigger(
                url: resourceLink(resource),
                builder: (context, state, start) => _card(
                  resource,
                  label: state.isBusy
                      ? 'Downloading ${state.percentLabel}'
                      : 'Download',
                  onTap: state.isBusy ? () {} : start,
                ),
              )
            else
              _card(
                resource,
                label: _actionLabel(resource),
                onTap: () => _handleTap(context, resource),
              ),
            const SizedBox(height: AppSpacing.cardGap),
          ],
        ],
      ),
    );
  }
}
