import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/profile/profile_sheet.dart';
import '../../../components/professional/profile/social_link_sheet.dart';
import '../../../models/professional/profile_entries.dart';
import '../../../store/professional/profile_store.dart';
import 'entry_list_screen.dart';

/// Social media links (web `handle_professional_social_media_links_*`).
class SocialLinksScreen extends StatelessWidget {
  const SocialLinksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileStore>();
    final links = store.profile?.socialLinks ?? const <SocialLink>[];
    return EntryListScreen(
      title: 'Social links',
      noun: 'link',
      emptyMessage:
          'Add LinkedIn or your website so employers can learn more about you.',
      items: [for (final l in links) (title: l.title, subtitle: l.url)],
      onOpenSheet: (index) => ProfileSheet.show<void>(
        context,
        (_) => SocialLinkSheet(link: index == null ? null : links[index]),
      ),
      onDelete: (index) => store.deleteSocialLink(links[index].id),
      isDeleting: (index) =>
          store.isBusy(ProfileBusyKeys.social(links[index].id)),
    );
  }
}
