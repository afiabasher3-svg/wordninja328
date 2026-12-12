import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/models/topic.dart';
import 'package:wordninja/screens/game_screen.dart';

Topic makeTopic(int id, String name, String emoji, Color theme, Color bg) {
  return Topic(
    id: id,
    name: name,
    emoji: emoji,
    bgColor: bg,
    themeColor: theme,
  );
}

void main() {
  final animals = makeTopic(
    1,
    'Animals',
    '🐶',
    const Color(0xFFFF9800),
    const Color(0xFFFFF3E0),
  );
  final food = makeTopic(
    2,
    'Food',
    '🍎',
    const Color(0xFFF44336),
    const Color(0xFFFFEBEE),
  );

  // These tests only read getters of the widget, so there is no need to
  // pump it on screen. We just create the object and check its values.

  group('GameScreen game type flags (if / else conditions)', () {
    // Each row: gameType, isTimeAttack, isFreePlay, usesLives
    final cases = <List<Object>>[
      ['survival', false, false, true],
      ['time_attack', true, false, false],
      ['free_play', false, true, false],
      ['zen', false, true, false], // backward-compatible alias of free_play
      ['unknown_type', false, false, false],
      ['', false, false, false],
      ['SURVIVAL', false, false, false], // comparison is case sensitive
    ];

    // Loop: one test per row of the table above.
    for (final c in cases) {
      final type = c[0] as String;
      test('gameType "$type" sets the correct flags', () {
        final screen = GameScreen(
          mode: 'easy',
          topics: [animals],
          gameType: type,
        );

        expect(screen.isTimeAttack, equals(c[1]));
        expect(screen.isFreePlay, equals(c[2]));
        expect(screen.usesLives, equals(c[3]));
      });
    }

    test('default gameType is survival', () {
      final screen = GameScreen(mode: 'easy', topics: [animals]);

      expect(screen.gameType, equals('survival'));
      expect(screen.usesLives, isTrue);
    });

    test('exactly one of the three modes is true for known game types', () {
      for (final type in ['survival', 'time_attack', 'free_play', 'zen']) {
        final screen = GameScreen(
          mode: 'easy',
          topics: [animals],
          gameType: type,
        );
        final flags = [
          screen.isTimeAttack,
          screen.isFreePlay,
          screen.usesLives,
        ];

        expect(flags.where((f) => f).length, equals(1),
            reason: 'gameType "$type" should enable exactly one mode');
      }
    });
  });

  group('GameScreen topic getters (loops over topics)', () {
    test('single topic returns its own values', () {
      final screen = GameScreen(mode: 'easy', topics: [animals]);

      expect(screen.topicIds, equals([1]));
      expect(screen.topicName, equals('Animals'));
      expect(screen.topicEmoji, equals('🐶'));
      expect(screen.topicId, equals(1));
    });

    test('multiple topics are joined in the given order', () {
      final screen = GameScreen(mode: 'easy', topics: [animals, food]);

      expect(screen.topicIds, equals([1, 2]));
      expect(screen.topicName, equals('Animals + Food'));
      expect(screen.topicEmoji, equals('🐶 🍎'));
    });

    test('changing the order changes the joined text and the main topic', () {
      final screen = GameScreen(mode: 'easy', topics: [food, animals]);

      expect(screen.topicName, equals('Food + Animals'));
      expect(screen.topicId, equals(2));
    });

    test('theme and background colors come from the first topic', () {
      final screen = GameScreen(mode: 'easy', topics: [animals, food]);

      expect(screen.themeColor, equals(const Color(0xFFFF9800)));
      expect(screen.bgColor, equals(const Color(0xFFFFF3E0)));
    });

    test('topicIds length matches the number of topics (many topics)', () {
      final many = List.generate(
        5,
        (i) => makeTopic(
          i + 1,
          'Topic${i + 1}',
          '⭐',
          Colors.blue,
          Colors.white,
        ),
      );
      final screen = GameScreen(mode: 'easy', topics: many);

      expect(screen.topicIds.length, equals(5));
      expect(screen.topicIds, equals([1, 2, 3, 4, 5]));
      expect(screen.topicName.split(' + ').length, equals(5));
    });

    test('empty topic list gives empty ids and empty text', () {
      final screen = GameScreen(mode: 'easy', topics: const []);

      expect(screen.topicIds, isEmpty);
      expect(screen.topicName, equals(''));
      expect(screen.topicEmoji, equals(''));
    });

    test('empty topic list throws StateError for first-topic getters', () {
      final screen = GameScreen(mode: 'easy', topics: const []);

      expect(() => screen.topicId, throwsStateError);
      expect(() => screen.themeColor, throwsStateError);
      expect(() => screen.bgColor, throwsStateError);
    });
  });
}
