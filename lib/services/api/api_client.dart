import 'dart:async';
import 'dart:convert';
import 'dart:io' show HttpClient, SocketException;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../config/app_config.dart';
import '../../models/common/user_role.dart';
import '../../utils/token_storage.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';
import 'api_response.dart';
import 'mock_fixtures.dart';

const Duration _requestTimeout = Duration(seconds: 30);

/// Time allowed to open the connection; a dead network fails fast instead of
/// waiting for the whole [_requestTimeout].
const Duration _connectTimeout = Duration(seconds: 15);

/// Bodies at least this big are decoded off the UI isolate.
const int _isolateDecodeBytes = 64 * 1024;

/// Read-only GETs: identical calls made while one is in flight share it.
/// Endpoints that change data with a GET (cancel, delete) are not listed.
const Set<String> _shareableGets = {
  ApiEndpoints.userDashboardDetails,
  ApiEndpoints.professionalUpdatedHome,
  ApiEndpoints.professionalRecommended,
  ApiEndpoints.helpVideosDetails,
  ApiEndpoints.getMarketplace,
  ApiEndpoints.getTrainingData,
  ApiEndpoints.jobRecommendationUsage,
  '/employer_profile_dashboard',
};

/// File uploads (resume parsing, photos) can take much longer than a normal call.
const Duration _uploadTimeout = Duration(seconds: 120);
const int _unauthorizedStatus = 401;
const String _sessionExpiredMessage = 'Session has expired';
const String _unauthorizedUserMessage = 'Unauthorized User';

/// 401 messages after which the web refreshes the token instead of logging out.
const Set<String> _refreshableMessages = {
  'Token expired',
  'Invalid Token',
  'Invalid token. Please try again.',
};

/// The Flutter equivalent of `services/axios`: one client that adds the
/// Bearer token and role header, renews the token once when it has expired,
/// signs the user out when the session is over, and unwraps the
/// `{ error_code, data }` envelope. The token and the `x-role` header follow
/// [role], which stays professional until an employer signs in.
class ApiClient {
  ApiClient({required TokenStorage tokens, http.Client? client})
    : _tokens = tokens, // ignore: prefer_initializing_formals
      _http =
          client ?? IOClient(HttpClient()..connectionTimeout = _connectTimeout);

  final TokenStorage _tokens;
  final http.Client _http;
  final StreamController<void> _sessionExpired =
      StreamController<void>.broadcast();
  Future<bool>? _refreshing;
  final Map<String, Future<ApiResponse>> _inFlightGets = {};

  /// Whose session the next calls belong to; set by `RoleStore`.
  UserRole role = UserRole.professional;

  /// Fires when the session ended server-side; the app signs the user out.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  bool get isMock => AppConfig.useMock;

  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? authHeaders,
  }) {
    if (authHeaders != null || !_shareableGets.contains(path)) {
      return _send('GET', path, query: query, authHeaders: authHeaders);
    }
    final key = '${role.headerValue} $path $query';
    return _inFlightGets[key] ??= _send('GET', path, query: query).whenComplete(() {
      // A block body: returning the removed future would make it await itself.
      _inFlightGets.remove(key);
    });
  }

  /// [authHeaders] replaces the stored Bearer token, e.g. Basic auth for login
  /// or a one-off token from an email link. Such calls are never renewed.
  Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? authHeaders,
  }) => _send('POST', path, body: body, authHeaders: authHeaders);

  /// Multipart form post (web: `FormData`), for endpoints that take files or
  /// form fields.
  Future<ApiResponse> postForm(
    String path, {
    Map<String, String> fields = const {},
    List<http.MultipartFile> files = const [],
  }) => _send('POST', path, form: fields, files: files);

  Future<ApiResponse> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    Map<String, String>? form,
    List<http.MultipartFile> files = const [],
    Map<String, String>? authHeaders,
    bool retried = false,
  }) async {
    final isAbsolute = path.startsWith('http');
    if (isMock) {
      return readMockFixture(
        isAbsolute ? Uri.parse(path).path : path,
        role: role,
        authHeaders: authHeaders,
      );
    }

    // An absolute address (the Flue agent worker) replaces the API base, as
    // an absolute URL does in axios.
    final uri = Uri.parse(isAbsolute ? path : '${AppConfig.apiBaseUrl}$path')
        .replace(queryParameters: query?.map((k, v) => MapEntry(k, '$v')));
    final headers = authHeaders == null
        ? await _headers()
        : {'x-role': role.headerValue, ...authHeaders};
    final http.BaseRequest request;
    if (form != null) {
      request = http.MultipartRequest(method, uri)
        ..fields.addAll(form)
        ..files.addAll(files)
        ..headers.addAll(headers);
    } else {
      request = http.Request(method, uri)
        ..headers.addAll({'Content-Type': 'application/json', ...headers})
        ..body = body == null ? '' : jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http
            .send(request)
            .timeout(form == null ? _requestTimeout : _uploadTimeout),
      );
    } on SocketException {
      throw const ApiException(kNetworkErrorMessage, code: kNetworkErrorCode);
    } on TimeoutException {
      throw const ApiException(kNetworkErrorMessage, code: kNetworkErrorCode);
    } on http.ClientException {
      throw const ApiException(kNetworkErrorMessage, code: kNetworkErrorCode);
    }

    final parsed = await _parse(response);
    final isSessionCall =
        authHeaders == null && path != ApiEndpoints.renewAccessToken;
    final isUnauthorized =
        response.statusCode == _unauthorizedStatus ||
        parsed.errorCode == _unauthorizedStatus;
    if (!isUnauthorized || !isSessionCall) return parsed;

    if (parsed.message == _sessionExpiredMessage ||
        parsed.message == _unauthorizedUserMessage) {
      return _expire();
    }
    if (_refreshableMessages.contains(parsed.message) && !retried) {
      if (await _refreshToken()) {
        return _send(
          method,
          path,
          query: query,
          body: body,
          form: form,
          files: files,
          retried: true,
        );
      }
      return _expire();
    }
    return parsed;
  }

  /// A GET that returns the raw file (web: `responseType: "blob"`), with the
  /// response headers (`x-resume-name`). Throws [ApiException] on failure.
  Future<({Uint8List bytes, Map<String, String> headers})> getBytes(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    if (isMock) throw const ApiException('No file in mock mode');
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path')
        .replace(queryParameters: query?.map((k, v) => MapEntry(k, '$v')));
    try {
      final response = await _http
          .get(uri, headers: await _headers())
          .timeout(_uploadTimeout);
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        throw ApiException(
          'Could not load the file',
          code: response.statusCode,
        );
      }
      return (bytes: response.bodyBytes, headers: response.headers);
    } on SocketException {
      throw const ApiException(kNetworkErrorMessage, code: kNetworkErrorCode);
    } on TimeoutException {
      throw const ApiException(kNetworkErrorMessage, code: kNetworkErrorCode);
    } on http.ClientException {
      throw const ApiException(kNetworkErrorMessage, code: kNetworkErrorCode);
    }
  }

  Future<Map<String, String>> _headers() async {
    final token = await _tokens.readAccess(role: role);
    return {
      'x-role': role.headerValue,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<ApiResponse> _parse(http.Response response) async {
    final Object? decoded;
    try {
      final bytes = response.bodyBytes;
      decoded = bytes.length >= _isolateDecodeBytes
          ? await Isolate.run(() => jsonDecode(utf8.decode(bytes)))
          : jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw ApiException(
        'Unexpected server response',
        code: response.statusCode,
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw ApiException(
        'Unexpected server response',
        code: response.statusCode,
      );
    }
    return ApiResponse.fromJson(decoded);
  }

  Never _expire() {
    _sessionExpired.add(null);
    throw const ApiException(
      'Your session has expired. Please log in again.',
      code: _unauthorizedStatus,
    );
  }

  /// Calls `/renewal_access_token` with the current Bearer token, as the web
  /// does. Concurrent expiries share one renewal.
  Future<bool> _refreshToken() =>
      _refreshing ??= _renew().whenComplete(() => _refreshing = null);

  Future<bool> _renew() async {
    final renewedRole = role;
    try {
      final res = await _http
          .get(
            Uri.parse(
              '${AppConfig.apiBaseUrl}${ApiEndpoints.renewAccessToken}',
            ),
            headers: await _headers(),
          )
          .timeout(_requestTimeout);
      final parsed = await _parse(res);
      final data = parsed.data;
      final access = data is Map ? data['access_token'] as String? : null;
      if (!(parsed.errorCode == 0 || parsed.errorCode == 200) ||
          access == null) {
        return false;
      }
      await _tokens.save(access, role: renewedRole);
      return true;
    } on Exception {
      return false;
    }
  }
}
