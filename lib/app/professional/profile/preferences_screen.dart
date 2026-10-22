import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../store/professional/profile_store.dart';
import '../../../validate/professional/profile_validators.dart';
import 'profile_text_edit_screen.dart';
import '../../../components/common/fields/field_requirement.dart';

/// Free-text job preferences (web `handle_update_professional_preference_details`).
class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.read<ProfileStore>();
    return ProfileTextEditScreen(
      title: 'Preferences',
      label: 'Job preferences',
      requirement: FieldRequirement.required,
      hint: 'Share with potential employers about your job preferences',
      initial: store.profile?.preferences ?? '',
      errorKey: 'preferences',
      validate: validatePreferences,
      save: store.savePreferences,
    );
  }
}
