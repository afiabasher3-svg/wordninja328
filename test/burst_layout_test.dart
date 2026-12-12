import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:wordninja/utils/burst_layout.dart';

/// Absolute positions of the balloons after the burst finishes.
List<Offset> finalPositions(int count, double screenWidth, double motherX) {
  final startX = motherX
      .clamp(kBurstMinX, screenWidth - kBurstRightMargin)
      .toDouble();
  final offsets = burstOffsets(
    count: count,
    screenWidth: screenWidth,
    motherX: motherX,
  );
  return [for (final o in offsets) Offset(startX + o.dx, o.dy)];
}

void main() {
  group('burstOffsets: number of balloons', () {
    test('0 balloons gives an empty list', () {
      expect(
        burstOffsets(count: 0, screenWidth: 400, motherX: 150),
        isEmpty,
      );
    });

    test('1 balloon stays at the mother position', () {
      final offsets = burstOffsets(count: 1, screenWidth: 400, motherX: 150);

      expect(offsets, equals([Offset.zero]));
    });

    test('2 balloons: one goes left, one goes right, same height', () {
      final o = burstOffsets(count: 2, screenWidth: 400, motherX: 150);

      expect(o.length, equals(2));
      expect(o[0].dx, closeTo(-62.5, 0.001));
      expect(o[1].dx, closeTo(62.5, 0.001));
      expect(o[0].dy, closeTo(o[1].dy, 0.001));
    });

    test('3 balloons: two go to the sides, the middle one comes down', () {
      final o = burstOffsets(count: 3, screenWidth: 400, motherX: 150);

      expect(o.length, equals(3));
      expect(o[0].dx, closeTo(-125, 0.001)); // left
      expect(o[1].dx, closeTo(0, 0.001)); // middle
      expect(o[2].dx, closeTo(125, 0.001)); // right
      expect(o[0].dy, closeTo(o[2].dy, 0.001)); // both sides at same height
      expect(o[1].dy, greaterThan(o[0].dy)); // middle is lower (dy > 0 = down)
      expect(o[1].dy - o[0].dy, greaterThanOrEqualTo(kBurstMinStagger));
    });
  });

  group('burstOffsets: screen edges', () {
    test('mother at the left edge: the group slides right, nothing < 10', () {
      final pos = finalPositions(3, 400, 10);

      for (final p in pos) {
        expect(p.dx, greaterThanOrEqualTo(kBurstMinX - 0.001));
      }
      // The three balloons are still spread apart, not squashed together.
      expect(pos[1].dx - pos[0].dx, closeTo(125, 0.001));
      expect(pos[2].dx - pos[1].dx, closeTo(125, 0.001));
    });

    test('mother at the right edge: the group slides left, nothing > max', () {
      const width = 400.0;
      final pos = finalPositions(3, width, width - 120);

      for (final p in pos) {
        expect(p.dx, lessThanOrEqualTo(width - kBurstRightMargin + 0.001));
      }
      expect(pos[1].dx - pos[0].dx, closeTo(125, 0.001));
      expect(pos[2].dx - pos[1].dx, closeTo(125, 0.001));
    });
  });

  group('burstOffsets: narrow screen', () {
    test('gap shrinks but the middle balloon goes lower to compensate', () {
      final o = burstOffsets(count: 3, screenWidth: 320, motherX: 100);

      // span = 320 - 120 - 10 = 190, so the horizontal gap is only 95.
      expect(o[1].dx - o[0].dx, closeTo(95, 0.001));
      // needed vertical difference = sqrt(125^2 - 95^2) = 81.24
      expect(o[1].dy - o[0].dy, closeTo(sqrt(125 * 125 - 95 * 95), 0.01));
    });
  });

  group('burstOffsets: balloons never overlap (loops)', () {
    // Loop over many screen widths, mother positions and counts.
    for (final width in [250.0, 280.0, 320.0, 360.0, 400.0, 480.0, 600.0]) {
      for (final count in [2, 3]) {
        test('width $width, $count balloons', () {
          final mothers = [
            0.0,
            10.0,
            100.0,
            200.0,
            width - 120,
            width,
          ];

          for (final motherX in mothers) {
            final pos = finalPositions(count, width, motherX);

            for (var i = 0; i < pos.length; i++) {
              // 1) Every balloon stays inside the playable area.
              expect(pos[i].dx, greaterThanOrEqualTo(kBurstMinX - 0.001));
              expect(
                pos[i].dx,
                lessThanOrEqualTo(width - kBurstRightMargin + 0.001),
              );

              // 2) No two balloons are closer than one balloon width.
              for (var j = i + 1; j < pos.length; j++) {
                final distance = (pos[i] - pos[j]).distance;
                expect(
                  distance,
                  greaterThanOrEqualTo(kBurstBalloonWidth),
                  reason: 'balloons $i and $j overlap '
                      '(width $width, mother $motherX)',
                );
              }
            }
          }
        });
      }
    }
  });
}
