import 'dart:async';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;

import '../../../services/api/api_exception.dart';

/// Shown when a write fails because there is no connection.
const String kOfflineMessage =
    'You are offline. Check your connection and try again.';

/// True for failures caused by the network itself (no route, DNS, timeout).
/// `ApiClient` reports them as `ApiException` with [kNetworkErrorCode]; raw
/// exceptions from other callers are recognised too.
bool isNetworkError(Object error) =>
    (error is ApiException && error.code == kNetworkErrorCode) ||
    error is SocketException ||
    error is TimeoutException ||
    error is http.ClientException;
