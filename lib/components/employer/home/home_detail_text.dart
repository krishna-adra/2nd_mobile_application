import 'package:flutter/material.dart';

import '../../../stylesheet/app_text.dart';

/// A paragraph of a `HomeDetailCard`: 14px with relaxed line height.
class HomeDetailText extends StatelessWidget {
  const HomeDetailText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.bodyMedium.copyWith(height: 1.55));
}
