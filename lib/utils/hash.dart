import 'dart:convert';

import 'package:crypto/crypto.dart';

/// SHA-256 hex digest. The web app hashes passwords with this before sending,
/// so the backend never receives them in clear text.
String sha256Hex(String input) => sha256.convert(utf8.encode(input)).toString();

/// HTTP Basic header value, used by `/login`.
String basicAuthHeader(String username, String password) =>
    'Basic ${base64.encode(utf8.encode('$username:$password'))}';
