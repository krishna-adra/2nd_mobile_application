import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/profile/additional_info_sheet.dart';
import '../../../components/professional/profile/profile_sheet.dart';
import '../../../models/professional/profile_entries.dart';
import '../../../store/professional/profile_store.dart';
import 'entry_list_screen.dart';

/// Additional information notes (web `handle_professional_additional_info_*`).
class AdditionalInfoScreen extends StatelessWidget {
  const AdditionalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileStore>();
    final notes = store.profile?.additionalInfo ?? const <AdditionalInfo>[];
    return EntryListScreen(
      title: 'Additional info',
      noun: 'entry',
      emptyMessage: 'Add awards, certifications or volunteering to stand out.',
      items: [for (final n in notes) (title: n.title, subtitle: n.description)],
      onOpenSheet: (index) => ProfileSheet.show<void>(
        context,
        (_) => AdditionalInfoSheet(info: index == null ? null : notes[index]),
      ),
      onDelete: (index) => store.deleteAdditionalInfo(notes[index].id),
      isDeleting: (index) =>
          store.isBusy(ProfileBusyKeys.info(notes[index].id)),
    );
  }
}
