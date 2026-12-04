import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/utils/error_helper.dart';

void main() {
  group('friendlyError branch order (if / else-if chain)', () {
    const invalidLogin = '❌ Incorrect email or password. Please try again.';
    const notConfirmed = '📧 Please verify your email before logging in.';
    const alreadyExists = '⚠️ An account with this email already exists.';
    const tooMany = '⏳ Too many attempts. Please wait a moment and try again.';
    const network = '🌐 Network error. Please check your connection.';
    const generic = '⚠️ Something went wrong. Please try again.';

    // Each row: raw error text, expected message.
    // When a text matches more than one condition, the first `if` wins.
    final cases = <String, String>{
      // single matches
      'Invalid login credentials': invalidLogin,
      'invalid_credentials': invalidLogin,
      'Email not confirmed': notConfirmed,
      'User already registered': alreadyExists,
      'rate limit reached': tooMany,
      '429 Too Many Requests': tooMany,
      'network failure': network,
      'connection timeout': network,
      // no match
      'something else': generic,
      '': generic,
      // case sensitivity: contains() is case sensitive
      'NETWORK ERROR': generic,
      'invalid login credentials': generic,
      // several conditions at once: the earlier `if` wins
      'rate limit and network error': tooMany,
      'Invalid login credentials after network timeout': invalidLogin,
      'Email not confirmed (429)': notConfirmed,
      'User already registered, network slow': alreadyExists,
    };

    // Loop: one test per row.
    for (final entry in cases.entries) {
      test('"${entry.key}" -> ${entry.value}', () {
        expect(friendlyError(entry.key), equals(entry.value));
      });
    }

    test('every result is a non-empty message', () {
      for (final raw in cases.keys) {
        expect(friendlyError(raw), isNotEmpty);
      }
    });
  });

  group('isValidEmail with many inputs (loops)', () {
    test('accepts all valid emails', () {
      const valid = [
        'test@example.com',
        'a@b.co',
        'first.last@sub.domain.com',
        'user-name@my-site.org',
        'user_123@mail.net',
        'UPPER@EXAMPLE.COM',
      ];

      for (final email in valid) {
        expect(isValidEmail(email), isTrue, reason: '$email should be valid');
      }
    });

    test('rejects all invalid emails', () {
      const invalid = [
        '',
        'plainaddress',
        '@example.com',
        'user@',
        'user@domain',
        'user@@example.com',
        'user@.com',
        'user@domain..com',
        'user @example.com',
        'user@exam ple.com',
        'user@domain.c',
      ];

      for (final email in invalid) {
        expect(isValidEmail(email), isFalse,
            reason: '$email should be invalid');
      }
    });

    test('rejects emails with a + sign (limitation of the current regex)', () {
      // user+tag@example.com is valid in real life, but the regex only
      // allows letters, digits, underscore, dot and hyphen before the @.
      expect(isValidEmail('user+tag@example.com'), isFalse);
    });
  });
}
