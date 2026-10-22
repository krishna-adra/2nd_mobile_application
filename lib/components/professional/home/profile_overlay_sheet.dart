import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../json/common/auth_json.dart';
import '../../../models/professional/next_chapter.dart';
import '../../../services/api/api_exception.dart';
import '../../../store/professional/profile_overlay_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import 'next_chapter_fields.dart';
import 'profile_overlay_footer.dart';

const String _kFillAll = 'Please fill in all required fields';
const String _kNote =
    '✦ Just a few more details — tell us what you’re looking for.';
const double _kSheetHeight = 0.92;

/// How the overlay ended; [edit] means "Edit Profile" (open the profile tab).
enum ProfileOverlayResult { confirmed, edit, closed }

/// "Review your profile" overlay shown after sign-in when `/login` reported
/// `resume_builder_model` (web: modal `professional_profile_overlay`). It
/// cannot be dismissed: only Confirm or Edit Profile (both save the answers)
/// end it; a failed load closes it until the next sign-in.
class ProfileOverlaySheet extends StatefulWidget {
  const ProfileOverlaySheet({
    super.key,
    required this.name,
    required this.email,
  });

  /// Account name and email shown and sent (web: `user_details`).
  final String name;
  final String email;

  static Future<ProfileOverlayResult> show(
    BuildContext context, {
    required String name,
    required String email,
  }) async {
    final result = await showModalBottomSheet<ProfileOverlayResult>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.bg,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => ProfileOverlaySheet(name: name, email: email),
    );
    return result ?? ProfileOverlayResult.closed;
  }

  @override
  State<ProfileOverlaySheet> createState() => _ProfileOverlaySheetState();
}

class _ProfileOverlaySheetState extends State<ProfileOverlaySheet> {
  ResumeBuilderData? _data;
  NextChapter _answers = const NextChapter();
  Map<String, String> _errors = const {};
  ProfileOverlayResult? _saving;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final store = context.read<ProfileOverlayStore>();
    final navigator = Navigator.of(context);
    try {
      final data = await store.fetch();
      if (!mounted) return;
      setState(() {
        _data = data;
        _answers = data.answers;
      });
    } on ApiException {
      store.closeForSession();
      if (navigator.mounted) navigator.pop(ProfileOverlayResult.closed);
    }
  }

  Future<void> _submit(ProfileOverlayResult result) async {
    final errors = _answers.validate();
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      showToast(context, _kFillAll);
      return;
    }
    final store = context.read<ProfileOverlayStore>();
    final navigator = Navigator.of(context);
    setState(() => _saving = result);
    try {
      await store.confirm(_answers, email: widget.email);
      if (navigator.mounted) navigator.pop(result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = null);
      showToast(context, e.message);
    }
  }

  void _handleChanged(NextChapter next) => setState(() {
    _answers = next;
    _errors = const {};
  });

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final height = MediaQuery.sizeOf(context).height * _kSheetHeight;
    return PopScope(
      canPop: false,
      child: SizedBox(
        height: height,
        child: data == null ? const _Loading() : _body(data),
      ),
    );
  }

  Widget _body(ResumeBuilderData data) {
    final name = widget.name;
    final busy = _saving != null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Review your profile',
                  style: AppText.titleLarge,
                ),
              ),
              if (name.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(name, style: AppText.titleSmall),
              ],
              const SizedBox(height: AppSpacing.lg),
              const Text('About', style: AppText.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(data.about, style: AppText.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              Text(
                _kNote,
                style: AppText.bodyMedium.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.md),
              NextChapterFields(
                auth: context.read<AuthJson>(),
                answers: _answers,
                errors: _errors,
                onChanged: _handleChanged,
              ),
            ],
          ),
        ),
        ProfileOverlayFooter(
          savingConfirm: _saving == ProfileOverlayResult.confirmed,
          isBusy: busy,
          onConfirm: () => _submit(ProfileOverlayResult.confirmed),
          onEdit: () => _submit(ProfileOverlayResult.edit),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: AppSpacing.md),
        Text('Getting your profile...', style: AppText.bodyMedium),
      ],
    );
  }
}
