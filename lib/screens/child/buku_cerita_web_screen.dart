import 'package:flutter/material.dart';
import '../../core/api/api_constants.dart';
import 'child_web_module_screen.dart';

/// Launches the web-based branching "Buku Cerita Interaktif" powered by
/// `si-cehat-story-pack-v1` hosted at `${ApiConstants.gameWebUrl}/buku-cerita/index.html`.
class BukuCeritaWebScreen extends StatelessWidget {
  const BukuCeritaWebScreen({super.key});

  static Uri buildGameUri() =>
      ChildWebModuleScreen.buildModuleUri('/buku-cerita/index.html');

  @override
  Widget build(BuildContext context) {
    assert(ApiConstants.gameWebUrl.isNotEmpty);
    return const ChildWebModuleScreen(
      appBarTitle: 'Buku Cerita Detektif Gizi 📖',
      path: '/buku-cerita/index.html',
      fallbackEmoji: '📖',
      fallbackHeading: 'Buku Cerita Interaktif (Web)',
      fallbackDescription:
          'Jelajahi 15 cerita bercabang & kumpulkan 8 lencana petualangan bersama Rara & Dito!',
      fallbackButtonLabel: 'Buka Buku Cerita',
    );
  }
}
