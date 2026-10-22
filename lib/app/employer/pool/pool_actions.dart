import 'package:flutter/widgets.dart';

import '../../../components/employer/pool/pool_invite_sheet.dart';
import '../../../components/employer/pool/pool_share_sheet.dart';
import '../../../models/employer/pool_professional.dart';
import '../employer_routes.dart';

/// What the employer can do with a pool professional from the list or the
/// full profile: open the profile, invite to apply, share the link.
abstract final class PoolActions {
  static Future<void> openProfile(
    BuildContext context,
    PoolProfessional professional,
  ) {
    return Navigator.pushNamed(
      context,
      EmployerRoutes.poolProfile,
      arguments: professional,
    );
  }

  static Future<void> invite(
    BuildContext context,
    PoolProfessional professional,
  ) => PoolInviteSheet.show(context, professional);

  static Future<void> share(
    BuildContext context,
    PoolProfessional professional,
  ) => PoolShareSheet.show(context, professional);
}
