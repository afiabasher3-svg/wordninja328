// lib/utils/burst_layout.dart
//
// Pure layout logic for the Synonym Pop "burst": when the mother balloon is
// popped, up to 3 synonym balloons fly out of it. This file only decides WHERE
// each balloon ends up (relative to the mother), so it can be unit tested
// without any widget, timer or screen.
//
// Layout rules
//   3 balloons: two go to the left / right side, the third (middle) comes a
//               little DOWN, so the three never stack on top of each other.
//   2 balloons: one goes left, one goes right.
//   1 balloon : stays where the mother was.

import 'dart:math';
import 'dart:ui' show Offset;

/// Width of a synonym (power) balloon, see _buildBalloon in game_screen.dart.
const double kBurstBalloonWidth = 115.0;

/// Extra empty space we want between two balloons.
const double kBurstMinGap = 10.0;

/// Smallest allowed distance between the centres of two balloons.
const double kBurstMinDistance = kBurstBalloonWidth + kBurstMinGap;

/// Left limit of a balloon's x, same as the clamp used in game_screen.dart.
const double kBurstMinX = 10.0;

/// Right limit is (screenWidth - kBurstRightMargin), same clamp as above.
const double kBurstRightMargin = 120.0;

/// The middle balloon is always at least this many px lower than the sides.
const double kBurstMinStagger = 45.0;

/// The vertical difference never grows beyond this many px.
const double kBurstMaxStagger = 100.0;

/// Returns the final offset (dx, dy) of each synonym balloon, measured from
/// the mother balloon's position. Positive dy means DOWN on the screen.
///
/// [count] must be 0..3 (the game never bursts more than 3 synonyms).
List<Offset> burstOffsets({
  required int count,
  required double screenWidth,
  required double motherX,
}) {
  assert(count <= 3, 'a burst has at most 3 synonym balloons');

  if (count <= 0) return const [];

  final minX = kBurstMinX;
  final maxX = max(minX, screenWidth - kBurstRightMargin);
  final startX = motherX.clamp(minX, maxX).toDouble();

  // One balloon: it simply stays at the mother's position.
  if (count == 1) return const [Offset.zero];

  final three = count >= 3;
  final span = maxX - minX;

  // Horizontal distance between two neighbouring balloons. Normally it is the
  // full safe distance; on a narrow screen it shrinks so nobody leaves it.
  final gap = min(kBurstMinDistance, three ? span / 2 : span);

  final relativeX = three ? [-gap, 0.0, gap] : [-gap / 2, gap / 2];
  final half = three ? gap : gap / 2;

  // Slide the whole group inside the screen (instead of clamping each balloon
  // separately, which would squash two balloons onto the same x).
  final center = startX.clamp(minX + half, maxX - half).toDouble();

  // If the horizontal gap is smaller than the safe distance, make up for it
  // with a vertical difference so that distance(centre_a, centre_b) stays safe.
  final needed =
      sqrt(max(0.0, kBurstMinDistance * kBurstMinDistance - gap * gap));
  final minStagger = three ? kBurstMinStagger : 0.0;
  final stagger = needed.clamp(minStagger, kBurstMaxStagger).toDouble();

  final relativeY = three
      ? [-stagger / 2, stagger / 2, -stagger / 2] // sides up, middle down
      : [-stagger / 2, stagger / 2];

  return [
    for (var i = 0; i < relativeX.length; i++)
      Offset(center + relativeX[i] - startX, relativeY[i]),
  ];
}
