import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/fields/app_text_field.dart';
import '../../../components/common/fields/location_field.dart';
import '../../../components/common/fields/select_field.dart';
import '../../../components/common/skeleton/form_skeleton.dart';
import '../../../components/employer/common/employer_footer_buttons.dart';
import '../../../components/employer/common/employer_form_scaffold.dart';
import '../../../json/common/auth_json.dart';
import '../../../json/employer/pool_profile_json.dart';
import '../../../models/employer/employer_org_profile.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../../validate/employer/employer_profile_validators.dart';
import '../../../components/common/fields/field_requirement.dart';

typedef _Lists = (AuthJson, PoolProfileJson);

/// "Organisation details" edit page (board App-Emp-EditOrg): website,
/// organisation type and industry sector. The location is shown but cannot be
/// changed, as on the web. Saves to `/update_company_details`.
class EmployerEditOrgScreen extends StatefulWidget {
  const EmployerEditOrgScreen({super.key});

  @override
  State<EmployerEditOrgScreen> createState() => _EmployerEditOrgScreenState();
}

class _EmployerEditOrgScreenState extends State<EmployerEditOrgScreen> {
  late final EmployerOrgProfile? _profile = context
      .read<EmployerProfileStore>()
      .profile;
  late final _website = TextEditingController(text: _profile?.website ?? '');
  late final Future<_Lists> _lists = (
    AuthJson.load(),
    PoolProfileJson.load(),
  ).wait;
  Option? _type;
  Option? _sector;
  bool _seeded = false;
  FormErrors _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    _website.dispose();
    super.dispose();
  }

  /// Preselects the saved type and sector once the option lists are loaded.
  void _seed(_Lists lists) {
    if (_seeded) return;
    _seeded = true;
    _type = lists.$2.organizationTypes
        .where((o) => o.label == _profile?.orgType)
        .firstOrNull;
    _sector = lists.$1.industries
        .where((o) => o.label == _profile?.sector)
        .firstOrNull;
  }

  Future<void> _save() async {
    final website = _website.text.trim();
    final errors = validateOrganisationDetails(
      orgType: _type?.label,
      sector: _sector?.label,
      city: _profile?.city,
      country: _profile?.country,
      websiteUrl: website,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _saving = true);
    final error = await context.read<EmployerProfileStore>().saveOrganisation(
      orgType: _type!.label,
      sector: _sector!.label,
      website: website,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showToast(context, error);
      return;
    }
    showToast(context, 'Organisation details updated');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return EmployerFormScaffold(
      title: 'Organisation details',
      footer: EmployerFooterButtons(
        primaryLabel: _saving ? 'Saving...' : 'Save',
        isLoading: _saving,
        onPrimary: _save,
      ),
      body: FutureBuilder<_Lists>(
        future: _lists,
        builder: (context, snapshot) {
          final lists = snapshot.data;
          if (lists == null) return const FormSkeleton(fields: 4);
          _seed(lists);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.lg,
              AppSpacing.gutter,
              AppSpacing.lg,
            ),
            children: [
              AppTextField(
                controller: _website,
                label: 'Website',
                requirement: FieldRequirement.required,
                hint: 'Enter your website',
                errorText: _errors['website_url'],
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 18),
              SelectField(
                label: 'Organisation type',
                requirement: FieldRequirement.required,
                options: lists.$2.organizationTypes,
                value: _type,
                errorText: _errors['org_type'],
                onChanged: (o) => setState(() => _type = o),
              ),
              const SizedBox(height: 18),
              LocationField(
                label: 'Location',
                requirement: FieldRequirement.required,
                value: _profile?.location,
                enabled: false,
                onSelected: (_) {},
              ),
              const SizedBox(height: 6),
              const _LocationNote(),
              const SizedBox(height: 18),
              SelectField(
                label: 'Industry sector',
                requirement: FieldRequirement.required,
                options: lists.$1.industries,
                value: _sector,
                errorText: _errors['sector'],
                onChanged: (o) => setState(() => _sector = o),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LocationNote extends StatelessWidget {
  const _LocationNote();

  @override
  Widget build(BuildContext context) {
    return Text(
      'The location cannot be changed. Please contact support for help.',
      style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w500),
    );
  }
}
