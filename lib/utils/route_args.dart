import 'package:flutter/material.dart';

/// Reads route arguments without crashing when the page was opened without
/// them (browser reload, deep link): returns an empty map instead of throwing.
Map<String, dynamic> routeArgs(BuildContext context) {
  final args = ModalRoute.of(context)?.settings.arguments;
  if (args is Map) return Map<String, dynamic>.from(args);
  return <String, dynamic>{};
}
