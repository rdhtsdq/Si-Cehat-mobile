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

  group('Warm Orange & Cream theme tokens & WCAG AA contrast', () {
    test('uses Warm Orange & Cream global palette', () {
      expect(AppColors.primary, const Color(0xFFC44D12));
      expect(AppColors.bg, const Color(0xFFFFF8EE));
      expect(AppColors.primarySoft, const Color(0xFFFFF0DB));
      expect(AppColors.primarySoft2, const Color(0xFFFFE4C4));
      expect(AppColors.text, const Color(0xFF2B1B12));
    });

    test('all primary and child text/background pairs meet WCAG AA (>= 4.5)', () {
      final pairs = <(String, Color, Color)>[
        ('onPrimary on primary', AppColors.onPrimary, AppColors.primary),
        ('text on bg (cream)', AppColors.text, AppColors.bg),
        ('textMuted on bg (cream)', AppColors.textMuted, AppColors.bg),
        ('text on primarySoft', AppColors.text, AppColors.primarySoft),
        ('primaryDark on primarySoft2', AppColors.primaryDark, AppColors.primarySoft2),
        ('Child ink on tangerine', ChildColors.ink, ChildColors.tangerine),
        ('Child ink on honey', ChildColors.ink, ChildColors.honey),
        ('Child ink on cream', ChildColors.ink, ChildColors.cream),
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
