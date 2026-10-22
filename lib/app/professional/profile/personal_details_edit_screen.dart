import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/skeleton/form_skeleton.dart';

import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/personal_details_form.dart';
import '../../../json/common/auth_json.dart';
import '../../../json/professional/profile_json.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';

typedef _Lists = (AuthJson, ProfileJson);

Future<_Lists> _loadLists() async =>
    (await AuthJson.load(), await ProfileJson.load());

/// Edit page for the personal details shown on the previous screen.
class PersonalDetailsEditScreen extends StatefulWidget {
  const PersonalDetailsEditScreen({super.key});

  @override
  State<PersonalDetailsEditScreen> createState() =>
      _PersonalDetailsEditScreenState();
}

class _PersonalDetailsEditScreenState extends State<PersonalDetailsEditScreen> {
  final Future<_Lists> _lists = _loadLists();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileStore>().profile;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const PageHeader(title: 'Edit personal details'),
          Expanded(
            child: FutureBuilder<_Lists>(
              future: _lists,
              builder: (context, snapshot) {
                final lists = snapshot.data;
                if (lists == null || profile == null) {
                  return const FormSkeleton();
                }
                return PersonalDetailsForm(
                  profile: profile,
                  auth: lists.$1,
                  lists: lists.$2,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
