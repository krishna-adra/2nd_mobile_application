import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/employer/profile/delete_member_dialog.dart';
import '../../../components/employer/profile/logo_update_sheet.dart';
import '../../../components/employer/profile/team_member_sheet.dart';
import '../../../json/employer/pool_profile_json.dart';
import '../../../models/employer/employer_org_profile.dart';
import '../../../models/employer/team_access.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../../utils/toast.dart';

/// What the Me tab does beyond showing data: change or remove the logo, and
/// add, edit or delete hiring team members. Each flow opens its sheet, calls
/// the store and toasts the outcome.
abstract final class ProfileActions {
  /// Who is looking at the team, from the signed-in user's header data.
  static TeamViewer viewerOf(BuildContext context) {
    final summary = context.read<UserStore>().summary;
    return TeamViewer(
      userRole: summary?.userRole ?? '',
      email: summary?.email ?? '',
      pricingCategory: summary?.pricingCategory ?? '',
    );
  }

  static Future<void> changeLogo(
    BuildContext context,
    EmployerOrgProfile profile,
  ) async {
    final store = context.read<EmployerProfileStore>();
    final result = await LogoUpdateSheet.show(context, profile);
    if (result == null || !context.mounted) return;
    if (result.isRemove) {
      final error = await store.deleteLogo();
      if (context.mounted) showToast(context, error ?? 'Logo removed');
      return;
    }
    final file = result.file;
    if (file == null) return;
    final error = await store.uploadLogo(file);
    if (context.mounted) showToast(context, error ?? 'Logo updated');
  }

  /// Opens the add form, or the edit form for [member].
  static Future<void> editMember(
    BuildContext context, {
    HiringMember? member,
  }) async {
    final viewer = viewerOf(context);
    final data = await PoolProfileJson.load();
    if (!context.mounted) return;
    await TeamMemberSheet.show(
      context,
      data: data,
      viewer: viewer,
      member: member,
    );
  }

  static Future<void> deleteMember(
    BuildContext context, {
    required HiringMember member,
    required String organisation,
  }) async {
    final store = context.read<EmployerProfileStore>();
    if (!await confirmDeleteMember(
          context,
          member: member,
          organisation: organisation,
        ) ||
        !context.mounted) {
      return;
    }
    final error = await store.deleteMember(member.userId);
    if (context.mounted) {
      showToast(context, error ?? '${member.fullName} was removed');
    }
  }
}
