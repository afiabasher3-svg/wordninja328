import 'package:flutter/material.dart';

class WordTile {
  String word;
  double x, y;
  bool isActive, isPower, isPopping;
  Color balloonColor;

  // --- Synonym Pop (mother/burst) mode ---

  /// True for the mother balloon (the original word), false for synonym balloons.
  bool isMother;

  /// Groups a mother balloon and its synonym balloons together.
  String? synonymGroupId;

  /// The original (mother) word for synonym balloons; null for normal balloons.
  String? originalWord;

  /// Starting x position of the burst animation.
  double burstStartX;

  /// Horizontal offset (left/right) the balloon travels during the burst.
  double burstTargetOffsetX;

  /// Starting y position of the burst animation.
  double burstStartY;

  /// Vertical offset the balloon travels during the burst
  /// (negative = up, positive = down).
  double burstTargetOffsetY;

  /// Upward "pop" velocity; decays every tick (so it is not final).
  /// (No longer used by the burst animation, kept for compatibility.)
  double vy;

  /// Remaining ticks of the burst animation; 0 means the animation is done.
  int burstTicksRemaining;

  WordTile({
    required this.word,
    required this.x,
    required this.y,
    this.isActive = false,
    this.isPower = false,
    this.isPopping = false,
    required this.balloonColor,
    this.isMother = false,
    this.synonymGroupId,
    this.originalWord,
    this.burstStartX = 0,
    this.burstTargetOffsetX = 0,
    this.burstStartY = 0,
    this.burstTargetOffsetY = 0,
    this.vy = 0,
    this.burstTicksRemaining = 0,
  });
}
