import 'package:flutter/material.dart';

import '../../../public/app_images.dart';

/// The Navi (2nd Careers) logo, the web chatbot's avatar image, drawn as a
/// round badge of [size] logical pixels. Decorative: wrap in `Semantics` where
/// a label is needed.
class NaviLogo extends StatelessWidget {
  const NaviLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        AppImages.naviLogo,
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
