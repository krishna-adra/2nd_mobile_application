import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'toast.dart';

const String _kCopied = 'Link copied';

/// Opens the system share sheet with [text] (usually a link). If the sheet
/// cannot open, the text is copied instead so the user is never left empty
/// handed. Returns whether the share sheet opened.
Future<bool> shareText(
  BuildContext context,
  String text, {
  String? subject,
}) async {
  if (text.trim().isEmpty) return false;
  try {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
    return true;
  } on Exception {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showToast(context, _kCopied);
    return false;
  }
}
