import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/common/user_role.dart';
import '../../store/common/role_store.dart';
import '../../store/common/session_store.dart';
import '../../stylesheet/app_colors.dart';
import 'app_routes.dart';
import 'role_routes.dart';

/// Web `ProfAuth` equivalent. Without a token it remembers the wanted route
/// and sends the user to login; otherwise it shows [child] immediately. A
/// route of the other role (an employer on a professional page or the reverse)
/// is replaced by the signed-in role's home.
class AuthGuard extends StatefulWidget {
  const AuthGuard({super.key, required this.routeName, required this.child});

  final String routeName;
  final Widget child;

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  bool get _signedIn => context.read<SessionStore>().isSignedIn;

  UserRole get _role => context.read<RoleStore>().role;

  bool get _isWrongRole {
    final routeRole = roleOfRoute(widget.routeName);
    return routeRole != null && routeRole != _role;
  }

  bool get _allowed => _signedIn && !_isWrongRole;

  @override
  void initState() {
    super.initState();
    if (!_allowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
    }
  }

  void _redirect() {
    if (!mounted) return;
    if (_signedIn) {
      unawaited(Navigator.pushReplacementNamed(context, homeRouteFor(_role)));
      return;
    }
    context.read<SessionStore>().redirectTo = widget.routeName;
    unawaited(Navigator.pushReplacementNamed(context, AppRoutes.login));
  }

  @override
  Widget build(BuildContext context) {
    return _allowed
        ? widget.child
        : const Scaffold(backgroundColor: AppColors.bg);
  }
}
