import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/theme/app_colors.dart';
import 'package:si_cehat_mobile/core/theme/child_theme.dart';

double _channelLuminance(int channel8Bit) {
  final srgb = channel8Bit / 255.0;
  return srgb <= 0.03928
      ? srgb / 12.92
      : math.pow((srgb + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color c) {
  final r = _channelLuminance((c.r * 255.0).round());
  final g = _channelLuminance((c.g * 255.0).round());
  final b = _channelLuminance((c.b * 255.0).round());
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Parent Calm Sage & Child Warm Orange & Cream theme tokens', () {
    test('keeps Parent Mode Calm Sage palette', () {
      expect(AppColors.primary, const Color(0xFF4A6E54));
      expect(AppColors.bg, const Color(0xFFFFFCF6));
      expect(AppColors.primarySoft, const Color(0xFFEAF4F0));
      expect(AppColors.text, const Color(0xFF1D2B29));
    });

    test('uses Warm Orange & Cream palette for Child Mode', () {
      expect(ChildColors.primary, const Color(0xFFC44D12));
      expect(ChildColors.cream, const Color(0xFFFFF7E8));
      expect(ChildColors.tangerine, const Color(0xFFFF8A2B));
      expect(ChildColors.honey, const Color(0xFFFFC947));
      expect(
        ChildTheme.themeData.appBarTheme.backgroundColor,
        ChildColors.primary,
      );
    });

    test('all Parent and Child text/background pairs meet WCAG AA (>= 4.5)', () {
      final pairs = <(String, Color, Color)>[
        ('Parent onPrimary on primary', AppColors.onPrimary, AppColors.primary),
        ('Parent text on bg', AppColors.text, AppColors.bg),
        ('Child onPrimary on primary', ChildColors.onPrimary, ChildColors.primary),
        ('Child primaryDeep on softOrange2', ChildColors.primaryDeep, ChildColors.softOrange2),
        ('Child ink on tangerine', ChildColors.ink, ChildColors.tangerine),
        ('Child ink on honey', ChildColors.ink, ChildColors.honey),
        ('Child ink on cream', ChildColors.ink, ChildColors.cream),
        ('Child inkMuted on cream', ChildColors.inkMuted, ChildColors.cream),
        ('white on gardenGreen', Colors.white, ChildColors.gardenGreen),
        ('white on berryPurple', Colors.white, ChildColors.berryPurple),
        ('white on skyWater', Colors.white, ChildColors.skyWater),
      ];

      for (final (label, fg, bg) in pairs) {
        final ratio = _contrastRatio(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$label contrast was ${ratio.toStringAsFixed(2)}:1 (< 4.5:1)',
        );
      }
    });

    test('ChildSizes enforces large kid-friendly touch targets (>= 52dp)', () {
      expect(ChildSizes.touchTarget, greaterThanOrEqualTo(52.0));
      expect(ChildTheme.themeData.useMaterial3, isTrue);
    });
  });
}
