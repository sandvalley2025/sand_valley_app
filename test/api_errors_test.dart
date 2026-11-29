import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sand_valley/services/api_errors.dart';

void main() {
  group('friendlyError', () {
    test('ApiException keeps its own message', () {
      expect(friendlyError(const ApiException('Nope')), 'Nope');
    });

    test('timeouts and network failures are readable, never raw', () {
      expect(friendlyError(TimeoutException('x')), contains('taking too long'));
      expect(
        friendlyError(Exception('ClientException with SocketException: Failed host lookup')),
        contains('internet connection'),
      );
      expect(friendlyError(Exception('XMLHttpRequest error.')), contains('internet connection'));
    });

    test('arabic variants are used on request', () {
      expect(friendlyError(TimeoutException('x'), arabic: true), contains('الخادم'));
      expect(friendlyError(Exception('SocketException'), arabic: true), contains('الإنترنت'));
    });

    test('unknown errors never leak their text', () {
      final msg = friendlyError(StateError('secret internal detail'));
      expect(msg, isNot(contains('secret')));
    });

    test('bad JSON is reported as a server problem', () {
      expect(friendlyError(const FormatException('<html>')), contains('went wrong'));
    });
  });

  group('messageForResponse', () {
    String body(String m) => jsonEncode({'message': m});

    test('uses the backend message for client errors', () {
      expect(messageForResponse(401, body('Invalid credentials')), 'Invalid credentials');
      expect(messageForResponse(409, body('email already exist')), 'email already exist');
    });

    test('strips the decorative emoji prefix', () {
      expect(messageForResponse(404, body('❌ Place not found')), 'Place not found');
      expect(cleanServerMessage('✅ Done'), 'Done');
    });

    test('5xx hides backend details', () {
      final msg = messageForResponse(500, jsonEncode({'message': 'Add category error', 'error': 'MongoServerError'}));
      expect(msg, isNot(contains('Mongo')));
      expect(msg, contains('went wrong'));
    });

    test('token problems become a session-expired message', () {
      expect(messageForResponse(403, body('Invalid or expired token')), contains('session has expired'));
      expect(messageForResponse(401, body('No token provided')), contains('session has expired'));
      expect(isSessionExpired(403, body('Invalid or expired token')), isTrue);
      expect(isSessionExpired(403, body('Access denied: Admins only')), isFalse);
    });

    test('permission errors keep the backend wording', () {
      expect(messageForResponse(403, body('Access denied: Admins only')), 'Access denied: Admins only');
    });

    test('non JSON bodies fall back sensibly', () {
      expect(messageForResponse(404, '<html>Not Found</html>'), contains("couldn't find"));
      expect(messageForResponse(400, '', fallback: 'Custom'), 'Custom');
      expect(messageForResponse(502, '<html>Bad gateway</html>', arabic: true), contains('خطأ'));
    });

    test('413 and 429 are explained', () {
      expect(messageForResponse(413, ''), contains('too large'));
      expect(messageForResponse(429, body('Too many attempts, please wait')), 'Too many attempts, please wait');
    });
  });
}
