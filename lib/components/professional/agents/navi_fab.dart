import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../app/common/app_routes.dart';
import '../../../public/app_svgs.dart';
import '../../../store/professional/chatbot_store.dart';
import '../../../stylesheet/app_colors.dart';

/// Web `.btn_chatbot`: a 55px brand-blue circle holding the white 23px chat icon.
const double _kFabSize = 55;
const double _kFabIcon = 23;
const _fabShadow = [
  BoxShadow(color: Color(0x611E75BB), blurRadius: 24, offset: Offset(0, 10)),
];

/// The web's chatbot launcher: a round brand-blue "Chat with Navi" button with
/// the white chat icon (`public/icons.js` `chatbot_icon`). Place it as a
/// Scaffold's `floatingActionButton` on any signed-in page. A green dot shows
/// while a minimised conversation is still running.
class NaviFab extends StatelessWidget {
  const NaviFab({super.key, this.route = AppRoutes.navi});

  /// Where the button leads; the employer shell passes its own Navi route.
  final String route;

  @override
  Widget build(BuildContext context) {
    final hasChat = context.select<ChatbotStore, bool>(
      (s) => s.messages.isNotEmpty,
    );
    return Semantics(
      button: true,
      label: hasChat ? 'Resume chat with Navi' : 'Chat with Navi',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: _fabShadow,
            ),
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pushNamed(context, route),
                child: SizedBox(
                  width: _kFabSize,
                  height: _kFabSize,
                  child: Center(
                    child: SvgPicture.asset(
                      AppSvgs.naviLauncher,
                      width: _kFabIcon,
                      height: _kFabIcon,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (hasChat)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
