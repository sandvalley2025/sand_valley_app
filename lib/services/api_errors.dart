import 'dart:async';
import 'dart:convert';

/// Thrown by the HTTP layer; `toString()` is already user friendly so the
/// existing `catch (e) { ... '$e' ... }` blocks show a readable message.
class ApiException implements Exception {
  final String message;
  /// Same message in Arabic, used by the public (Arabic) screens.
  final String? messageAr;
  final int? statusCode;
  const ApiException(this.message, {this.messageAr, this.statusCode});

  @override
  String toString() => message;
}

const _networkEn = 'Cannot reach the server. Please check your internet connection and try again.';
const _networkAr = 'تعذر الاتصال بالخادم، تأكد من اتصالك بالإنترنت وحاول مرة أخرى.';
const _timeoutEn = 'The server is taking too long to respond. Please try again.';
const _timeoutAr = 'الخادم يستغرق وقتاً طويلاً للرد، حاول مرة أخرى.';
const _serverEn = 'Something went wrong on our side. Please try again in a moment.';
const _serverAr = 'حدث خطأ من جانبنا، حاول مرة أخرى بعد قليل.';
const _unknownEn = 'Something went wrong. Please try again.';
const _unknownAr = 'حدث خطأ ما، حاول مرة أخرى.';
const _sessionEn = 'Your session has expired. Please sign in again.';
const _sessionAr = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى.';

/// Turns any exception into a message that is safe to show to a person.
String friendlyError(Object error, {bool arabic = false}) {
  if (error is ApiException) return (arabic ? error.messageAr : null) ?? error.message;
  if (error is TimeoutException) return arabic ? _timeoutAr : _timeoutEn;
  if (error is FormatException) return arabic ? _serverAr : _serverEn;
  final text = error.toString();
  if (text.contains('SocketException') ||
      text.contains('ClientException') ||
      text.contains('Failed host lookup') ||
      text.contains('Connection refused') ||
      text.contains('XMLHttpRequest') ||
      text.contains('HandshakeException')) {
    return arabic ? _networkAr : _networkEn;
  }
  return arabic ? _unknownAr : _unknownEn;
}

/// Removes the decorative emoji the backend puts in front of some messages.
String cleanServerMessage(String message) =>
    message.replaceFirst(RegExp(r'^[\s✅❌⚠️\u{1F300}-\u{1FAFF}]+', unicode: true), '').trim();

String? _serverMessage(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded['message'] is String) {
      final msg = cleanServerMessage(decoded['message'] as String);
      return msg.isEmpty ? null : msg;
    }
  } catch (_) {/* not JSON (e.g. an HTML error page) */}
  return null;
}

/// Friendly message for a non-success HTTP response.
/// Client errors (4xx) use the backend's own message when it has one because the
/// backend writes them for people ("Invalid credentials", "email already exist").
String messageForResponse(int status, String body, {bool arabic = false, String? fallback}) {
  final server = _serverMessage(body);
  if (status >= 500) return arabic ? _serverAr : _serverEn;
  if (status == 401 || status == 403) {
    if (isSessionExpired(status, body)) return arabic ? _sessionAr : _sessionEn;
    if (server != null) return server;
    return arabic ? 'غير مسموح لك بتنفيذ هذا الإجراء.' : "You don't have permission to do this.";
  }
  if (status == 404 && server == null) {
    return arabic ? 'لم يتم العثور على البيانات المطلوبة.' : "We couldn't find what you were looking for.";
  }
  if (status == 413) {
    return arabic ? 'حجم الصورة كبير جداً.' : 'The image is too large (max 5 MB).';
  }
  if (status == 429) {
    return server ?? (arabic ? 'محاولات كثيرة، انتظر قليلاً ثم حاول مرة أخرى.' : 'Too many attempts. Please wait a few minutes.');
  }
  if (server != null) return server;
  return fallback ?? (arabic ? _unknownAr : _unknownEn);
}

/// True when the response says the stored login token is no longer valid.
bool isSessionExpired(int status, String body) {
  if (status != 401 && status != 403) return false;
  final m = (_serverMessage(body) ?? '').toLowerCase();
  return m.contains('token');
}
