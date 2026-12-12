import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/models/topic.dart';

void main() {
  group('Topic.hexToColor', () {
    // Loop: run the same check for many different inputs.
    final cases = <String, Color>{
      'FF0000': const Color(0xFFFF0000), // red
      '00FF00': const Color(0xFF00FF00), // green
      '0000FF': const Color(0xFF0000FF), // blue
      '000000': const Color(0xFF000000), // black
      'FFFFFF': const Color(0xFFFFFFFF), // white
      'ff00aa': const Color(0xFFFF00AA), // lowercase hex also works
    };

    for (final entry in cases.entries) {
      test('converts "${entry.key}" to the expected color', () {
        expect(Topic.hexToColor(entry.key), equals(entry.value));
      });
    }

    test('always produces a fully opaque color (alpha = 255)', () {
      for (final hex in cases.keys) {
        expect(Topic.hexToColor(hex).alpha, equals(255));
      }
    });

    test('throws FormatException for non-hex characters', () {
      expect(() => Topic.hexToColor('ZZZZZZ'), throwsFormatException);
    });

    test('throws FormatException when the hex string starts with #', () {
      expect(() => Topic.hexToColor('#FF0000'), throwsFormatException);
    });
  });

  group('Topic.fromMap', () {
    test('creates a Topic from a complete map', () {
      final topic = Topic.fromMap({
        'id': 1,
        'name': 'Animals',
        'emoji': '🐶',
        'bg_color': 'FFF3E0',
        'theme_color': 'FF9800',
      });

      expect(topic.id, equals(1));
      expect(topic.name, equals('Animals'));
      expect(topic.emoji, equals('🐶'));
      expect(topic.bgColor, equals(const Color(0xFFFFF3E0)));
      expect(topic.themeColor, equals(const Color(0xFFFF9800)));
    });

    test('creates different Topics from different maps (loop)', () {
      final rows = [
        {
          'id': 1,
          'name': 'Animals',
          'emoji': '🐶',
          'bg_color': 'FFF3E0',
          'theme_color': 'FF9800',
        },
        {
          'id': 2,
          'name': 'Food',
          'emoji': '🍎',
          'bg_color': 'FFEBEE',
          'theme_color': 'F44336',
        },
        {
          'id': 3,
          'name': 'Space',
          'emoji': '🚀',
          'bg_color': 'E8EAF6',
          'theme_color': '3F51B5',
        },
      ];

      final topics = rows.map(Topic.fromMap).toList();

      expect(topics.length, equals(3));
      for (var i = 0; i < rows.length; i++) {
        expect(topics[i].id, equals(rows[i]['id']));
        expect(topics[i].name, equals(rows[i]['name']));
        expect(topics[i].emoji, equals(rows[i]['emoji']));
      }
    });

    test('throws when a required key is missing', () {
      expect(
        () => Topic.fromMap({
          'id': 1,
          'emoji': '🐶',
          'bg_color': 'FFF3E0',
          'theme_color': 'FF9800',
        }),
        throwsA(isA<TypeError>()),
      );
    });

    test('throws when id has the wrong type', () {
      expect(
        () => Topic.fromMap({
          'id': '1', // String instead of int
          'name': 'Animals',
          'emoji': '🐶',
          'bg_color': 'FFF3E0',
          'theme_color': 'FF9800',
        }),
        throwsA(isA<TypeError>()),
      );
    });

    test('throws FormatException when a color is invalid', () {
      expect(
        () => Topic.fromMap({
          'id': 1,
          'name': 'Animals',
          'emoji': '🐶',
          'bg_color': 'not-a-color',
          'theme_color': 'FF9800',
        }),
        throwsFormatException,
      );
    });
  });
}
