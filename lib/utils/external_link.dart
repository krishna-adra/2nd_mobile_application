import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'toast.dart';

const String _kHttps = 'https';
const Set<String> _kAllowedSchemes = {'http', 'https', 'mailto', 'tel'};
const String _kDefaultFailure = 'Could not open the link.';
const String _kNoEmailApp = 'No email app found.';
final RegExp _hasScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');

/// Parses [raw] into a launchable address. Bare hosts such as
/// `video.example.org/watch/1` get `https://`; only http, https, mailto and
/// tel are accepted, so API data can never trigger another app scheme.
Uri? parseExternalUrl(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  final withScheme = _hasScheme.hasMatch(text) ? text : '$_kHttps://$text';
  final uri = Uri.tryParse(withScheme);
  if (uri == null || !_kAllowedSchemes.contains(uri.scheme.toLowerCase())) {
    return null;
  }
  final isWeb = uri.scheme == 'http' || uri.scheme == 'https';
  if (isWeb && uri.host.isEmpty) return null;
  return uri;
}

/// Opens [raw] in the external browser or the matching app. Returns whether
/// it launched; on failure shows [failureMessage] as a toast.
Future<bool> openUrl(
  BuildContext context,
  String raw, {
  String failureMessage = _kDefaultFailure,
}) async {
  final uri = parseExternalUrl(raw);
  final launched = uri != null && await _launch(uri);
  if (!launched && context.mounted) showToast(context, failureMessage);
  return launched;
}

/// Opens the mail app with a new message to [to].
Future<bool> openEmailApp(
  BuildContext context, {
  required String to,
  String subject = '',
  String body = '',
}) async {
  final uri = Uri(
    scheme: 'mailto',
    path: to,
    query: _query({'subject': subject, 'body': body}),
  );
  final launched = await _launch(uri);
  if (!launched && context.mounted) showToast(context, _kNoEmailApp);
  return launched;
}

/// Opens the mail app's inbox (no recipient), for "Check your email".
Future<bool> openInboxApp(BuildContext context) async {
  final launched = await _launch(Uri(scheme: 'mailto'));
  if (!launched && context.mounted) showToast(context, _kNoEmailApp);
  return launched;
}

String? _query(Map<String, String> params) {
  final parts = [
    for (final e in params.entries)
      if (e.value.isNotEmpty) '${e.key}=${Uri.encodeComponent(e.value)}',
  ];
  return parts.isEmpty ? null : parts.join('&');
}

Future<bool> _launch(Uri uri) async {
  try {
    if (!await canLaunchUrl(uri)) return false;
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}
