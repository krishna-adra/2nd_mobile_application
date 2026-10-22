import 'package:flutter/widgets.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';

/// Icon and colours of a notification row.
typedef EmployerNotificationTone = ({
  IconData icon,
  Color color,
  Color background,
});

const EmployerNotificationTone _renewalTone = (
  icon: AppIcons.verified,
  color: AppColors.success,
  background: AppColors.successTint,
);
const EmployerNotificationTone _applicationTone = (
  icon: AppIcons.jobs,
  color: AppColors.primaryDark,
  background: AppColors.primaryTint,
);
const EmployerNotificationTone _planTone = (
  icon: AppIcons.workspace,
  color: AppColors.actionDark,
  background: AppColors.errorTint,
);
const EmployerNotificationTone _generalTone = (
  icon: AppIcons.campaign,
  color: AppColors.primaryDark,
  background: AppColors.primaryTint,
);

const List<String> _renewalWords = ['renewed', 'renewal'];
const List<String> _applicationWords = [
  'application',
  'applied',
  'candidate',
  'job',
];
const List<String> _planWords = [
  'plan',
  'premium',
  'platinum',
  'subscription',
  'payment',
  'trial',
];

bool _mentions(String text, List<String> words) => words.any(text.contains);

/// The backend sends no notification type, so the look follows keywords in
/// the text: renewals green, applications blue, plan news orange.
EmployerNotificationTone employerNotificationTone(String message) {
  final text = message.toLowerCase();
  if (_mentions(text, _renewalWords)) return _renewalTone;
  if (_mentions(text, _applicationWords)) return _applicationTone;
  if (_mentions(text, _planWords)) return _planTone;
  return _generalTone;
}
