import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/utils/error_helper.dart';

void main() {
  group('friendlyError', () {
    test('returns the right message for wrong email or password', () {
      expect(
        friendlyError('AuthException: Invalid login credentials'),
        equals('❌ Incorrect email or password. Please try again.'),
      );
      expect(
        friendlyError('error code: invalid_credentials'),
        equals('❌ Incorrect email or password. Please try again.'),
      );
    });

    test('returns the right message when the email is not confirmed', () {
      expect(
        friendlyError('Email not confirmed'),
        equals('📧 Please verify your email before logging in.'),
      );
    });

    test('returns the right message when the user already exists', () {
      expect(
        friendlyError('User already registered'),
        equals('⚠️ An account with this email already exists.'),
      );
    });

    test('returns the right message for rate limit or HTTP 429', () {
      const expected =
          '⏳ Too many attempts. Please wait a moment and try again.';

      expect(friendlyError('email rate limit exceeded'), equals(expected));
      expect(friendlyError('HTTP 429'), equals(expected));
    });

    test('returns the right message for network or timeout errors', () {
      const expected = '🌐 Network error. Please check your connection.';

      expect(friendlyError('network is unreachable'), equals(expected));
      expect(friendlyError('request timeout'), equals(expected));
    });

    test('returns the generic message for an unknown error', () {
      const expected = '⚠️ Something went wrong. Please try again.';

      expect(friendlyError('some unknown failure'), equals(expected));
      expect(friendlyError(''), equals(expected));
    });
  });

  group('isValidEmail', () {
    test('returns true for valid emails', () {
      expect(isValidEmail('test@example.com'), isTrue);
      expect(isValidEmail('user.name@mail.co.uk'), isTrue);
      expect(isValidEmail('user-name@my-site.org'), isTrue);
      expect(isValidEmail('a_b123@domain.info'), isTrue);
    });

    test('returns false when the @ symbol is missing', () {
      expect(isValidEmail('userexample.com'), isFalse);
    });

    test('returns false when the domain has no dot', () {
      expect(isValidEmail('user@domain'), isFalse);
    });

    test('returns false when the part before or after @ is empty', () {
      expect(isValidEmail('@example.com'), isFalse);
      expect(isValidEmail('user@'), isFalse);
    });

    test('returns false when the last part (TLD) is only 1 character', () {
      expect(isValidEmail('user@domain.c'), isFalse);
    });

    test('returns false when the email contains a space', () {
      expect(isValidEmail('user @example.com'), isFalse);
      expect(isValidEmail('user@exam ple.com'), isFalse);
    });

    test('returns false for an empty string', () {
      expect(isValidEmail(''), isFalse);
    });

    test('returns false for TLDs longer than 4 characters (regex limit)', () {
      // Long TLDs such as .museum or .photography are actually valid,
      // but the current regex rejects them. This test documents that
      // limitation.
      expect(isValidEmail('user@domain.museum'), isFalse);
    });
  });
}
