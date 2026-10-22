import 'dart:convert';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';

import '../../models/common/user_role.dart';
import 'api_endpoints.dart';
import 'api_response.dart';

const String _mockRoot = 'assets/mock/';
const String _basicPrefix = 'Basic ';
const String _employerMockEmailPrefix = 'employer';

/// Mock mode: `/professional_applied_jobs` -> `assets/mock/professional_applied_jobs.json`.
/// Employer calls read `assets/mock/employer/<name>.json` first and fall back
/// to the shared fixture of the same name.
Future<ApiResponse> readMockFixture(
  String path, {
  required UserRole role,
  Map<String, String>? authHeaders,
}) async {
  final name = path.replaceFirst('/', '');
  final effectiveRole = path == ApiEndpoints.login
      ? _mockLoginRole(authHeaders) ?? role
      : role;
  final candidates = [
    if (effectiveRole != UserRole.professional)
      '$_mockRoot${effectiveRole.mockFolder}$name.json',
    '$_mockRoot$name.json',
  ];
  for (final asset in candidates) {
    try {
      final raw = await rootBundle.loadString(asset);
      return ApiResponse.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FlutterError {
      continue;
    }
  }
  // No fixture for this endpoint: behave like an empty success.
  return const ApiResponse(
    errorCode: 0,
    message: 'ok',
    data: <String, dynamic>{},
  );
}

/// The mock login has no server to tell the role, so an email starting with
/// "employer" signs in as an employer.
UserRole? _mockLoginRole(Map<String, String>? authHeaders) {
  final header = authHeaders?['Authorization'];
  if (header == null || !header.startsWith(_basicPrefix)) return null;
  try {
    final email = utf8
        .decode(base64Decode(header.substring(_basicPrefix.length)))
        .split(':')
        .first;
    return email.toLowerCase().startsWith(_employerMockEmailPrefix)
        ? UserRole.employer
        : null;
  } on FormatException {
    return null;
  }
}
