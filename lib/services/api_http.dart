// Drop-in replacement for `package:http/http.dart as http` used across the app.
// It adds a request timeout and turns transport failures (offline, DNS, timeout)
// into [ApiException]s whose message is readable, so every screen gets sane
// error text without each one re-implementing it.
import 'dart:async';
import 'package:http/http.dart' as raw;
import 'package:sand_valley/services/api_errors.dart';

export 'package:http/http.dart' show MultipartFile, Response, StreamedResponse, BaseRequest;
export 'package:sand_valley/services/api_errors.dart' show ApiException;

const Duration requestTimeout = Duration(seconds: 25);
const Duration uploadTimeout = Duration(seconds: 90);

Future<T> _guard<T>(Future<T> Function() call, Duration timeout) async {
  try {
    return await call().timeout(timeout);
  } on ApiException {
    rethrow;
  } catch (e) {
    throw ApiException(friendlyError(e), messageAr: friendlyError(e, arabic: true));
  }
}

Future<raw.Response> get(Uri url, {Map<String, String>? headers}) =>
    _guard(() => raw.get(url, headers: headers), requestTimeout);

Future<raw.Response> post(Uri url, {Map<String, String>? headers, Object? body}) =>
    _guard(() => raw.post(url, headers: headers, body: body), requestTimeout);

Future<raw.Response> put(Uri url, {Map<String, String>? headers, Object? body}) =>
    _guard(() => raw.put(url, headers: headers, body: body), requestTimeout);

Future<raw.Response> delete(Uri url, {Map<String, String>? headers, Object? body}) =>
    _guard(() => raw.delete(url, headers: headers, body: body), requestTimeout);

/// Multipart upload with a longer timeout and the same friendly failures.
class MultipartRequest extends raw.MultipartRequest {
  MultipartRequest(super.method, super.url);

  @override
  Future<raw.StreamedResponse> send() => _guard(() => super.send(), uploadTimeout);
}
