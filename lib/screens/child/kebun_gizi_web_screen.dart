import 'package:flutter/material.dart';
import '../../core/api/api_constants.dart';
import 'child_web_module_screen.dart';

/// Launches the web-based 16-bit "Kebun Gizi Pixel" HTML5 Canvas game
/// hosted at `${ApiConstants.gameWebUrl}/kebun-gizi/index.html`.
class KebunGiziWebScreen extends StatelessWidget {
  const KebunGiziWebScreen({super.key});

  static Uri buildGameUri() =>
      ChildWebModuleScreen.buildModuleUri('/kebun-gizi/index.html');

  @override
  Widget build(BuildContext context) {
    assert(ApiConstants.gameWebUrl.isNotEmpty);
    return const ChildWebModuleScreen(
      appBarTitle: 'Kebun Gizi Pixel 🌱',
      path: '/kebun-gizi/index.html',
      fallbackEmoji: '🌱',
      fallbackHeading: 'Kebun Gizi Pixel (Web)',
      fallbackDescription:
          'Mainkan game berkebun pixel art 16-bit untuk mengenal 10 sayur bergizi!',
      fallbackButtonLabel: 'Buka Kebun Gizi Pixel',
    );
  }
}
