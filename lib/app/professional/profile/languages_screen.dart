import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/skeleton/row_list_skeleton.dart';

import '../../../components/professional/profile/level_entry_sheet.dart';
import '../../../json/professional/profile_json.dart';
import '../../../models/professional/profile_entries.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../validate/professional/profile_validators.dart';
import 'level_entries_screen.dart';

/// Languages with proficiency (web `handle_professional_language_add_or_update` / `_delete`).
class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen({super.key});

  @override
  State<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  final Future<ProfileJson> _lists = ProfileJson.load();

  Future<String?> _save(
    ProfileStore store,
    String name,
    String level,
    LevelEntry? existing,
  ) => store.saveLanguage({
    'language_known': name,
    'language_level': level,
    'is_edit': existing != null,
    if (existing != null) 'language_id': existing.id,
  });

  @override
  Widget build(BuildContext context) {
    final languages =
        context.watch<ProfileStore>().profile?.languages ??
        const <LanguageSkill>[];
    return FutureBuilder<ProfileJson>(
      future: _lists,
      builder: (context, snapshot) {
        final lists = snapshot.data;
        if (lists == null) {
          return const Scaffold(
            backgroundColor: AppColors.bg,
            body: RowListSkeleton(),
          );
        }
        return LevelEntriesScreen(
          title: 'Languages',
          spec: LevelEntrySpec(
            noun: 'language',
            nameLabel: 'Language',
            levelLabel: 'Language level',
            names: lists.languages,
            levels: lists.languageLevels,
            nameIcon: AppIcons.language,
            nameErrorKey: 'language_known',
            levelErrorKey: 'language_level',
            validate: validateLanguage,
          ),
          entries: languages,
          save: _save,
          remove: (store, entry) => store.deleteLanguage(entry.id),
          busyKey: ProfileBusyKeys.language,
        );
      },
    );
  }
}
