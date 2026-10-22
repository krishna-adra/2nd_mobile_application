import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../store/professional/profile_store.dart';
import '../../../validate/professional/profile_validators.dart';
import 'profile_text_edit_screen.dart';
import '../../../components/common/fields/field_requirement.dart';

/// Short professional summary (web `handle_update_professional_about_details`).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.read<ProfileStore>();
    return ProfileTextEditScreen(
      title: 'About',
      label: 'About you',
      requirement: FieldRequirement.required,
      hint: 'Tell employers about your background and goals',
      initial: store.profile?.about ?? '',
      errorKey: 'about',
      validate: validateAbout,
      save: store.saveAbout,
    );
  }
}
