import 'package:flutter/material.dart';

import '../../../models/professional/learning_post.dart';
import '../../../stylesheet/app_spacing.dart';
import 'article_card.dart';
import 'learn_actions.dart';

/// Perspective articles; each opens on the website.
class PerspectivesSection extends StatelessWidget {
  const PerspectivesSection({super.key, required this.perspectives});

  final List<LearningPost> perspectives;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          for (final post in perspectives) ...[
            ArticleCard(
              title: post.title,
              summary: post.summary,
              image: post.image,
              meta: post.category,
              actionLabel: 'Read more',
              onTap: () => readArticle(context, post),
            ),
            const SizedBox(height: AppSpacing.cardGap),
          ],
        ],
      ),
    );
  }
}
