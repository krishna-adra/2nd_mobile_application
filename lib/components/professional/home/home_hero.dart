import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';

/// Top block of Home: [header] (top bar and greeting) with the profile
/// [card] 20px below it, inset by the screen gutter.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.header, required this.card});

  final Widget header;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.gutter,
            AppSpacing.gutter,
            0,
          ),
          child: card,
        ),
      ],
    );
  }
}
