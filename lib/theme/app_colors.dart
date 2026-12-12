import 'package:flutter/material.dart';

/// All Word Ninja colors live here. To change the look, edit only this file.
/// Light "educational" theme: white surfaces with green accents.
class AppColors {
  AppColors._();

  // -- Background / Surface ------------------------------
  static const Color bg = Color(0xFFF7FBF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD5E8D9);

  // -- Primary (green) -----------------------------------
  static const Color primary = Color(0xFF16A34A);
  static const Color buttonEnd =
      Color(0xFF22C55E); // end color of the button gradient
  static const Color primaryLight = Color(0xFF4ADE80);
  static const Color accent = Color(0xFF86EFAC);

  // -- Gold (reward / power / level up / Synonym Pop) ----
  static const Color gold = Color(0xFFF59E0B);
  static const Color goldDark = Color(0xFFD97706);

  // -- Status --------------------------------------------
  static const Color danger = Color(0xFFEF4444);
  static const Color errorSoft = Color(0xFFDC2626);
  static const Color success = Color(0xFF22C55E);
  static const Color successSoft = Color(0xFF15803D);

  // -- Text ----------------------------------------------
  static const Color textPrimary = Color(0xFF14301F);
  static const Color textSecondary = Color(0xFF5B7266);
  static const Color textHint = Color(0xFF9BB0A2);

  // -- Mode cards (white text sits on top of these) ------
  // Word Pop = green
  static const Color modeGreenDark = Color(0xFF14532D);
  static const Color modeGreen = Color(0xFF16A34A);
  // Synonym Pop = gold
  static const Color modeGoldDark = Color(0xFF92400E);
  static const Color modeGold = Color(0xFFD97706);

  // -- Gradients -----------------------------------------
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [primary, buttonEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
