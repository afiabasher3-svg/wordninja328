
import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/models/word_note.dart';
import 'package:wordninja/utils/error_helper.dart';

void main() {
  test('print the actual output of friendlyError', () {
    final result = friendlyError('network is unreachable');

    // print shows the real value in the terminal
    print('friendlyError result: $result');

    expect(result, equals('🌐 Network error. Please check your connection.'));
  });

  test('print the actual output of isValidEmail', () {
    const emails = [
      'test@example.com',
      'userexample.com',
      'user@domain',
    ];

    for (final email in emails) {
      print('$email -> ${isValidEmail(email)}');
    }

    expect(isValidEmail('test@example.com'), isTrue);
  });

  test('print the sessionKey of a WordNote', () {
    const note = WordNote(
      word: 'Happy',
      meaning: 'joyful',
      pronunciation: '/ˈhæpi/',
      topicId: 3,
      mode: 'easy',
      status: 'popped',
    );

    print('sessionKey: ${note.sessionKey}');

    expect(note.sessionKey, equals('happy_3_easy'));
  });
}
