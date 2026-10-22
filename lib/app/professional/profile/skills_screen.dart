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

/// Skills with levels (web `handle_professional_skills_add_or_update` / `_delete`).
class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final Future<ProfileJson> _lists = ProfileJson.load();

  Future<String?> _save(
    ProfileStore store,
    String name,
    String level,
    LevelEntry? existing,
  ) => store.saveSkill({
    'skill_name': name,
    'skill_level': level,
    'is_edit': existing != null,
    if (existing != null) 'skill_id': existing.id,
  });

  @override
  Widget build(BuildContext context) {
    final skills =
        context.watch<ProfileStore>().profile?.skills ?? const <Skill>[];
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
          title: 'Skills',
          spec: LevelEntrySpec(
            noun: 'skill',
            nameLabel: 'Skill',
            levelLabel: 'Skill level',
            names: lists.skills,
            levels: lists.skillLevels,
            nameIcon: AppIcons.psychology,
            nameErrorKey: 'skill_name',
            levelErrorKey: 'skill_level',
            validate: validateSkill,
          ),
          entries: skills,
          save: _save,
          remove: (store, entry) => store.deleteSkill(entry.id),
          busyKey: ProfileBusyKeys.skill,
        );
      },
    );
  }
}
