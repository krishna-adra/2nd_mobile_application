import 'package:flutter/material.dart';

import '../../../models/professional/learning_resource.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kInitialSize = 0.6;
const double _kMaxSize = 0.9;

/// Bottom sheet with a resource's full description.
Future<void> showResourceDetails(
  BuildContext context,
  LearningResource resource,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: _kInitialSize,
      maxChildSize: _kMaxSize,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.xl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(resource.title, style: AppText.titleMedium),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            resource.description,
            style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.55),
          ),
        ],
      ),
    ),
  );
}
