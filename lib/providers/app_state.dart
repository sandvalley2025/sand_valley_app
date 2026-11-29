// lib/providers/app_state.dart
import 'package:flutter/foundation.dart';

class AppState with ChangeNotifier {
  static const String productionUrl =
      'https://api.sand-valley.oneto-one.com/api/auth';

  // Override at build/run time without touching code:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api/auth
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Every build (debug, profile, release, web) talks to the VPS backend
  /// unless API_BASE_URL is given.
  static String get defaultUrl =>
      _override.isNotEmpty ? _override : productionUrl;

  String _baseUrl = defaultUrl;
  String get baseUrl => _baseUrl;

  // Optional: If you want to update the URL dynamically in the future
  void setBaseUrl(String url) {
    _baseUrl = url;
    notifyListeners();
  }
}
