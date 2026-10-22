import 'package:url_launcher/url_launcher.dart';

/// Opens a UPI, phone or mail link from a payment page in the app that
/// handles it. No `canLaunchUrl` check: custom schemes need manifest
/// `<queries>` for it, but launching works without. False when no app answers.
Future<bool> launchPaymentApp(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}
