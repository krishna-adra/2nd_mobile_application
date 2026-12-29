import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/community/community_find_list.dart';
import '../../../components/professional/community/community_hero_card.dart';
import '../../../components/professional/learn/bottom_action_bar.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../config/app_config.dart';
import '../../../models/professional/community_sso.dart';
import '../../../services/api/api_exception.dart';
import '../../../services/professional/learning_service.dart';
import '../../../store/common/session_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';

/// Address of the 2C Exchange (Discourse) community, supplied at build time
/// via `DISCOURSE_URL` in `.env` (web: `NEXT_PUBLIC_URL_DISCOURSE_URL`).
String get kDiscourseUrl => AppConfig.discourseUrl;

const double _kHeroTop = 16;
const double _kFindTop = 24;

/// Entry page of the 2C Exchange networking community, which lives on the web.
/// Opened from the Discourse login redirect it carries [sso], and completes
/// the handshake (web: `get_discourse_url`): `GET /sso` returns the community
/// address, which opens in the browser.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, this.sso});

  final CommunitySso? sso;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  @override
  void initState() {
    super.initState();
    final sso = widget.sso;
    if (sso != null && sso.hasHandshake) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _completeSso(sso));
    }
  }

  Future<void> _completeSso(CommunitySso sso) async {
    final email = context.read<SessionStore>().session?.email ?? '';
    String? url;
    try {
      url = await context.read<LearningService>().fetchDiscourseUrl(
        sso: sso.sso,
        sig: sso.sig,
        email: email,
      );
    } on ApiException {
      url = null;
    }
    if (!mounted || url == null) return;
    await openUrl(
      context,
      url,
      failureMessage: 'Could not open the community.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const SubPageHeader(title: 'Community'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                _kHeroTop,
                AppSpacing.gutter,
                AppSpacing.lg,
              ),
              children: [
                const CommunityHeroCard(),
                const SizedBox(height: _kFindTop),
                Semantics(
                  header: true,
                  child: Text(
                    'What you’ll find',
                    style: AppText.titleMedium.copyWith(height: 1.3),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const CommunityFindList(),
              ],
            ),
          ),
          BottomActionBar(
            label: 'Open the community',
            footnote: 'Opens in your browser',
            onPressed: () => openUrl(
              context,
              kDiscourseUrl,
              failureMessage: 'Could not open the community.',
            ),
          ),
        ],
      ),
    );
  }
}
