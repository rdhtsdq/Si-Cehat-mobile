import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';
import 'app_tokens.dart';

/// Playful "Warm Orange & Cream" tokens for Child Mode.
///
/// All foreground/background pairs are verified to meet WCAG AA (>= 4.5:1)
/// so text remains legible for children, parents, and older caregivers.
class ChildColors {
  const ChildColors._();

  static const Color primary = Color(0xFFC44D12);
  static const Color primaryDeep = Color(0xFF8F3408);
  static const Color softOrange = Color(0xFFFFF0DB);
  static const Color softOrange2 = Color(0xFFFFE4C4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color headerSubtitle = Color(0xFFFFE8D4);

  static const Color tangerine = Color(0xFFFF8A2B);
  static const Color tangerineDark = Color(0xFFC44D12);
  static const Color tangerineShadow = Color(0xFFD96A14);
  static const Color honey = Color(0xFFFFC947);
  static const Color honeyShadow = Color(0xFFDBA01A);
  static const Color cream = Color(0xFFFFF7E8);
  static const Color paper = Color(0xFFFFFDF7);
  static const Color ink = Color(0xFF2B1B12);
  static const Color inkMuted = Color(0xFF6D5B4E);
  static const Color border = Color(0xFFF2DEC6);

  static const Color gardenGreen = Color(0xFF2E7D4F);
  static const Color gardenBg = Color(0xFFE6F5EC);
  static const Color berryPurple = Color(0xFF6B4EAA);
  static const Color berryBg = Color(0xFFF2ECFF);
  static const Color skyWater = Color(0xFF1D6FA5);
  static const Color skyBg = Color(0xFFE6F4FC);
  static const Color storyTeal = Color(0xFF0E7470);
  static const Color storyBg = Color(0xFFE4F4F2);
}

class ChildSizes {
  const ChildSizes._();

  static const double touchTarget = 56.0;
  static const double navHeight = 68.0;
  static const double cardRadius = 24.0;
  static const double buttonRadius = 999.0;
}

class ChildTypography {
  const ChildTypography._();

  static TextStyle _base({
    required double size,
    required double height,
    FontWeight weight = FontWeight.w700,
    Color color = ChildColors.ink,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle get heroTitle => _base(size: 24, height: 30, weight: FontWeight.w800);
  static TextStyle get sectionTitle => _base(size: 18, height: 24, weight: FontWeight.w800);
  static TextStyle get cardTitle => _base(size: 16, height: 22, weight: FontWeight.w800);
  static TextStyle get body => _base(size: 14, height: 20, weight: FontWeight.w500);
  static TextStyle get caption => _base(
        size: 12,
        height: 17,
        weight: FontWeight.w600,
        color: ChildColors.inkMuted,
      );
  static TextStyle get button => _base(size: 15, height: 20, weight: FontWeight.w800);
}

class ChildTheme {
  const ChildTheme._();

  static ThemeData get themeData {
    final base = AppTheme.lightTheme;
    return base.copyWith(
      scaffoldBackgroundColor: ChildColors.cream,
      canvasColor: ChildColors.cream,
      splashColor: ChildColors.softOrange,
      highlightColor: ChildColors.softOrange.withValues(alpha: 0.6),
      colorScheme: base.colorScheme.copyWith(
        primary: ChildColors.primary,
        onPrimary: ChildColors.onPrimary,
        primaryContainer: ChildColors.softOrange,
        onPrimaryContainer: ChildColors.primaryDeep,
        secondary: ChildColors.tangerine,
        tertiary: ChildColors.honey,
        surface: ChildColors.paper,
        onSurface: ChildColors.ink,
        onSurfaceVariant: ChildColors.inkMuted,
        outline: ChildColors.border,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: ChildColors.primary,
        foregroundColor: ChildColors.onPrimary,
        iconTheme: const IconThemeData(color: ChildColors.onPrimary, size: 20),
        titleTextStyle: ChildTypography.sectionTitle.copyWith(
          color: ChildColors.onPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: ChildColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
          side: const BorderSide(color: ChildColors.border, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: ChildColors.paper,
        selectedColor: ChildColors.softOrange2,
        side: const BorderSide(color: ChildColors.border),
        secondaryLabelStyle: ChildTypography.caption.copyWith(
          color: ChildColors.primaryDeep,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: ChildColors.paper,
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: ChildColors.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: ChildColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: ChildColors.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ChildColors.tangerine,
          foregroundColor: ChildColors.ink,
          minimumSize: const Size(0, ChildSizes.touchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
          textStyle: ChildTypography.button,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ChildColors.primary,
          backgroundColor: ChildColors.paper,
          minimumSize: const Size(0, ChildSizes.touchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: ChildColors.primary, width: 1.5),
          shape: const StadiumBorder(),
          textStyle: ChildTypography.button.copyWith(color: ChildColors.primary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ChildColors.primary,
          minimumSize: const Size(44, 44),
        ),
      ),
    );
  }
}
