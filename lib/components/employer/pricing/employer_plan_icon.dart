import 'package:flutter/widgets.dart';

import '../../../public/app_icons.dart';

/// Icon of a plan by the key in `pricing.json` (Free is a gift, Express is a bolt, Premium a
/// medal, Platinum a diamond).
IconData employerPlanIcon(String key) => switch (key) {
  'bolt' => AppIcons.bolt,
  'workspace' => AppIcons.workspace,
  'gift' => AppIcons.gift,
  _ => AppIcons.diamond,
};
