import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/models/word_note.dart';

void main() {
  group('WordNote.sessionKey', () {
    test('builds the key from lowercase word, topicId and mode', () {
      const note = WordNote(
        word: 'Happy',
        meaning: 'joyful',
        pronunciation: '/ˈhæpi/',
        topicId: 3,
        mode: 'easy',
        status: 'popped',
      );

      expect(note.sessionKey, equals('happy_3_easy'));
    });

    test('words that differ only in letter case produce the same key', () {
      const a = WordNote(
        word: 'Apple',
        meaning: 'a fruit',
        pronunciation: 'a',
        topicId: 1,
        mode: 'easy',
        status: 'popped',
      );
      const b = WordNote(
        word: 'APPLE',
        meaning: 'a fruit',
        pronunciation: 'a',
        topicId: 1,
        mode: 'easy',
        status: 'missed',
      );

      expect(a.sessionKey, equals(b.sessionKey));
    });

    test('a different mode produces a different key', () {
      const easy = WordNote(
        word: 'run',
        meaning: 'to move fast',
        pronunciation: 'r',
        topicId: 1,
        mode: 'easy',
        status: 'popped',
      );
      const advanced = WordNote(
        word: 'run',
        meaning: 'to move fast',
        pronunciation: 'r',
        topicId: 1,
        mode: 'advanced',
        status: 'popped',
      );

      expect(easy.sessionKey, isNot(equals(advanced.sessionKey)));
    });
  });

  group('WordNote.fromMap', () {
    test('creates the object correctly when every field is present', () {
      final note = WordNote.fromMap({
        'id': 'abc-123',
        'word': 'brave',
        'meaning': 'showing courage',
        'pronunciation': '/breɪv/',
        'example_sentence': 'He is brave.',
        'topic_id': 5,
        'mode': 'advanced',
        'status': 'missed',
        'learned': true,
        'created_at': '2026-01-01T10:00:00Z',
      });

      expect(note.id, equals('abc-123'));
      expect(note.word, equals('brave'));
      expect(note.meaning, equals('showing courage'));
      expect(note.pronunciation, equals('/breɪv/'));
      expect(note.exampleSentence, equals('He is brave.'));
      expect(note.topicId, equals(5));
      expect(note.mode, equals('advanced'));
      expect(note.status, equals('missed'));
      expect(note.learned, isTrue);
      // The input string ends with 'Z', so DateTime.parse returns a UTC
      // date. We compare it with DateTime.utc to get an equal value.
      expect(note.createdAt, equals(DateTime.utc(2026, 1, 1, 10)));
    });

    test('falls back to default values when fields are missing', () {
      final note = WordNote.fromMap({});

      expect(note.id, isNull);
      expect(note.word, equals(''));
      expect(note.meaning, equals(''));
      expect(note.pronunciation, equals(''));
      expect(note.exampleSentence, equals(''));
      expect(note.topicId, equals(0));
      expect(note.mode, equals('easy'));
      expect(note.status, equals('popped'));
      expect(note.learned, isFalse);
      expect(note.createdAt, isNull);
    });

    test('converts topic_id to int when it arrives as a String', () {
      final note = WordNote.fromMap({'topic_id': '7'});

      expect(note.topicId, equals(7));
    });

    test('uses 0 when topic_id cannot be parsed', () {
      final note = WordNote.fromMap({'topic_id': 'abc'});

      expect(note.topicId, equals(0));
    });

    test('returns null for an invalid created_at instead of crashing', () {
      final note = WordNote.fromMap({'created_at': 'not-a-date'});

      expect(note.createdAt, isNull);
    });
  });

  group('WordNote.toUpsertMap', () {
    test('includes example_sentence when it is not empty', () {
      const note = WordNote(
        word: 'calm',
        meaning: 'peaceful',
        pronunciation: '/kɑːm/',
        exampleSentence: 'Stay calm.',
        topicId: 2,
        mode: 'easy',
        status: 'popped',
      );

      final map = note.toUpsertMap('user-1');

      expect(map['user_id'], equals('user-1'));
      expect(map['word'], equals('calm'));
      expect(map['topic_id'], equals(2));
      expect(map['example_sentence'], equals('Stay calm.'));
    });

    test('omits the example_sentence key when it is empty', () {
      const note = WordNote(
        word: 'calm',
        meaning: 'peaceful',
        pronunciation: '/kɑːm/',
        topicId: 2,
        mode: 'easy',
        status: 'popped',
      );

      final map = note.toUpsertMap('user-1');

      expect(map.containsKey('example_sentence'), isFalse);
    });

    test('does not send id or created_at in the upsert map', () {
      final note = WordNote(
        id: 'some-id',
        word: 'calm',
        meaning: 'peaceful',
        pronunciation: '/kɑːm/',
        topicId: 2,
        mode: 'easy',
        status: 'popped',
        createdAt: DateTime.utc(2026, 1, 1),
      );

      final map = note.toUpsertMap('user-1');

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
    });
  });

  group('WordNote.copyWith', () {
    const original = WordNote(
      word: 'swift',
      meaning: 'fast',
      pronunciation: '/swɪft/',
      topicId: 4,
      mode: 'advanced',
      status: 'missed',
    );

    test('changes only the given fields and keeps the rest', () {
      final updated = original.copyWith(learned: true, status: 'popped');

      expect(updated.learned, isTrue);
      expect(updated.status, equals('popped'));
      expect(updated.word, equals(original.word));
      expect(updated.meaning, equals(original.meaning));
      expect(updated.topicId, equals(original.topicId));
      expect(updated.mode, equals(original.mode));
    });

    test('keeps every value the same when nothing is passed', () {
      final copy = original.copyWith();

      expect(copy.status, equals(original.status));
      expect(copy.learned, equals(original.learned));
      expect(copy.id, equals(original.id));
    });

    test('can set id and createdAt', () {
      final date = DateTime.utc(2026, 5, 20);
      final saved = original.copyWith(id: 'new-id', createdAt: date);

      expect(saved.id, equals('new-id'));
      expect(saved.createdAt, equals(date));
    });
  });
}
