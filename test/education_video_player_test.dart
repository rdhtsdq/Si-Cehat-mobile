import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/api/api_constants.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/core/utils/video_source_resolver.dart';
import 'package:si_cehat_mobile/core/widgets/youtube_embedded_player.dart';
import 'package:si_cehat_mobile/data/models/education_model.dart';
import 'package:si_cehat_mobile/screens/education/education_detail_screen.dart';

void main() {
  group('VideoSourceResolver', () {
    test('resolves direct MP4, WebM, HLS, and relative backend upload URLs', () {
      final mp4 = VideoSourceResolver.resolve(
        videoUrl: 'https://cdn.example.com/media/gizi-anak.mp4?token=abc',
      );
      expect(mp4.kind, VideoSourceKind.directVideo);
      expect(mp4.isValid, isTrue);
      expect(mp4.isDirectVideo, isTrue);
      expect(mp4.badgeLabel, 'Video Edukasi');
      expect(mp4.externalActionLabel, 'Buka Video');

      final hls = VideoSourceResolver.resolve(
        videoUrl: 'https://stream.example.com/live/index.m3u8',
      );
      expect(hls.kind, VideoSourceKind.directVideo);

      final relative = VideoSourceResolver.resolve(
        videoUrl: '/uploads/videos/sarapan-sehat.mp4',
      );
      expect(relative.kind, VideoSourceKind.directVideo);
      expect(
        relative.playbackUrl,
        '${ApiConstants.baseUrl}/uploads/videos/sarapan-sehat.mp4',
      );

      final byMediaType = VideoSourceResolver.resolve(
        videoUrl: 'https://cdn.example.com/stream/42',
        mediaType: 'video_file',
      );
      expect(byMediaType.kind, VideoSourceKind.directVideo);
    });

    test('resolves Vimeo, Google Drive, Dailymotion, and Loom URLs', () {
      final vimeo = VideoSourceResolver.resolve(
        videoUrl: 'https://vimeo.com/76979871',
      );
      expect(vimeo.kind, VideoSourceKind.vimeo);
      expect(
        vimeo.playbackUrl,
        'https://player.vimeo.com/video/76979871?autoplay=1',
      );
      expect(vimeo.badgeLabel, 'Vimeo Video');
      expect(vimeo.externalActionLabel, 'Buka Vimeo');

      final drive = VideoSourceResolver.resolve(
        videoUrl: 'https://drive.google.com/file/d/1aBcDeFgHiJkLmN/view?usp=sharing',
      );
      expect(drive.kind, VideoSourceKind.googleDrive);
      expect(
        drive.playbackUrl,
        'https://drive.google.com/file/d/1aBcDeFgHiJkLmN/preview',
      );
      expect(drive.badgeLabel, 'Google Drive');
      expect(drive.externalActionLabel, 'Buka Drive');

      final dm = VideoSourceResolver.resolve(
        videoUrl: 'https://www.dailymotion.com/video/x8abc12',
      );
      expect(dm.kind, VideoSourceKind.dailymotion);
      expect(
        dm.playbackUrl,
        'https://www.dailymotion.com/embed/video/x8abc12?autoplay=1',
      );

      final loom = VideoSourceResolver.resolve(
        videoUrl: 'https://www.loom.com/share/abcdef123456',
      );
      expect(loom.kind, VideoSourceKind.loom);
      expect(
        loom.playbackUrl,
        'https://www.loom.com/embed/abcdef123456?autoplay=1',
      );
    });

    test('resolves generic HTTPS video/embed URLs and preserves YouTube', () {
      final generic = VideoSourceResolver.resolve(
        videoUrl: 'https://edukasi.kemkes.go.id/video/piring-makanku',
      );
      expect(generic.kind, VideoSourceKind.webEmbed);
      expect(generic.isValid, isTrue);
      expect(
        generic.playbackUrl,
        'https://edukasi.kemkes.go.id/video/piring-makanku',
      );

      final yt = VideoSourceResolver.resolve(
        videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
      );
      expect(yt.kind, VideoSourceKind.youtube);
      expect(yt.youtubeId, 'dQw4w9WgXcQ');
      expect(yt.badgeLabel, 'YouTube Video');
      expect(yt.externalActionLabel, 'Buka YouTube');
    });

    test('marks empty or malformed URLs as invalid', () {
      expect(VideoSourceResolver.resolve(videoUrl: '').isValid, isFalse);
      expect(
        VideoSourceResolver.resolve(videoUrl: 'not-a-valid-url').isValid,
        isFalse,
      );
    });
  });

  group('EducationModel non-YouTube parsing', () {
    test('classifies non-YouTube video items and resolves relative paths', () {
      final model = EducationModel.fromJson({
        'id': 'vid-mp4',
        'title': 'Panduan Bekal Rendah Gula',
        'category': 'artikel',
        'mediaType': 'mp4',
        'videoUrl': '/uploads/videos/bekal.mp4',
        'imageUrl': '/uploads/thumbs/bekal.jpg',
        'summary': 'Video panduan praktis.',
        'content': 'Isi materi.',
      });

      expect(model.type, 'video');
      expect(model.isYoutube, isFalse);
      expect(
        model.resolvedVideoUrl,
        '${ApiConstants.baseUrl}/uploads/videos/bekal.mp4',
      );
      expect(
        model.thumbnailUrl,
        '${ApiConstants.baseUrl}/uploads/thumbs/bekal.jpg',
      );
      expect(model.resolvedVideoSource.kind, VideoSourceKind.directVideo);
    });
  });

  group('EducationDetailScreen non-YouTube video rendering', () {
    testWidgets('renders direct MP4 video labels without YouTube copy', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final item = EducationModel(
        id: 'mp4-1',
        title: 'Cara Membaca Label Gula Kemasan',
        type: 'video',
        duration: '5 Menit',
        summary: 'Belajar membaca takaran gula di label nutrisi.',
        contentBody: 'Perhatikan gram gula per takaran saji.',
        videoUrl: 'https://cdn.example.com/videos/label-gula.mp4',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: EducationDetailScreen(item: item),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Putar Video'), findsOneWidget);
      expect(find.text('Buka Video'), findsOneWidget);
      expect(find.text('Buka YouTube'), findsNothing);
    });

    testWidgets('renders Vimeo & Google Drive action labels properly', (
      tester,
    ) async {
      final vimeoItem = EducationModel(
        id: 'vimeo-1',
        title: 'Senam Ceria Anak di Rumah',
        type: 'video',
        duration: '8 Menit',
        summary: 'Aktivitas fisik 15 menit.',
        contentBody: 'Lakukan pemanasan terlebih dahulu.',
        videoUrl: 'https://vimeo.com/76979871',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: EducationDetailScreen(item: vimeoItem),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Vimeo Video'), findsOneWidget);
      expect(find.text('Buka Vimeo'), findsOneWidget);

      final driveItem = EducationModel(
        id: 'drive-1',
        title: 'Menu Sarapan Rendah Glikemik',
        type: 'video',
        duration: '6 Menit',
        summary: 'Contoh sarapan sehat.',
        contentBody: 'Kombinasikan karbo kompleks dan protein.',
        videoUrl: 'https://drive.google.com/file/d/1aBcDeFgHiJ/view',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: EducationDetailScreen(item: driveItem),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Google Drive'), findsOneWidget);
      expect(find.text('Buka Drive'), findsOneWidget);
    });

    testWidgets('shows friendly error when video URL is empty', (tester) async {
      final emptyItem = EducationModel(
        id: 'empty-1',
        title: 'Video Belum Tersedia',
        type: 'video',
        duration: '3 Menit',
        summary: 'Ringkasan.',
        contentBody: 'Konten.',
        videoUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: EducationDetailScreen(item: emptyItem),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Putar Video'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('Tautan video tidak valid atau belum tersedia.'),
        findsOneWidget,
      );
    });
  });

  group('Education video forward & backward seek support', () {
    test('reports supportsSeek accurately by video source kind', () {
      expect(
        VideoSourceResolver.resolve(
          videoUrl: 'https://cdn.example.com/videos/gizi.mp4',
        ).supportsSeek,
        isTrue,
      );
      expect(
        VideoSourceResolver.resolve(
          videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
        ).supportsSeek,
        isTrue,
      );
      expect(
        VideoSourceResolver.resolve(
          videoUrl: 'https://vimeo.com/76979871',
        ).supportsSeek,
        isTrue,
      );
      expect(
        VideoSourceResolver.resolve(
          videoUrl: 'https://drive.google.com/file/d/1aBcDeFgHiJ/view',
        ).supportsSeek,
        isFalse,
      );
      expect(
        VideoSourceResolver.resolve(
          videoUrl: 'https://edukasi.kemkes.go.id/video/piring-makanku',
        ).supportsSeek,
        isFalse,
      );
    });

    test('builds HTML seek bridges for direct video, YouTube, and Vimeo', () {
      final directHtml = YouTubeEmbeddedPlayer.buildDirectVideoHtml(
        playbackUrl: 'https://cdn.example.com/videos/gizi.mp4',
        thumbnailUrl: 'https://cdn.example.com/thumbs/gizi.jpg',
      );
      expect(directHtml, contains('id="sicehat-video"'));
      expect(directHtml, contains('window.siCehatSeekBy'));
      expect(directHtml, contains('video.currentTime = target'));

      final ytHtml = YouTubeEmbeddedPlayer.buildEmbedIframeHtml(
        playbackUrl: 'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ?enablejsapi=1',
        kind: VideoSourceKind.youtube,
      );
      expect(ytHtml, contains("var provider = 'youtube'"));
      expect(ytHtml, contains("func: 'seekTo'"));
      expect(ytHtml, contains('window.siCehatSeekBy'));

      final vimeoHtml = YouTubeEmbeddedPlayer.buildEmbedIframeHtml(
        playbackUrl: 'https://player.vimeo.com/video/76979871?autoplay=1',
        kind: VideoSourceKind.vimeo,
      );
      expect(vimeoHtml, contains("var provider = 'vimeo'"));
      expect(vimeoHtml, contains("method: 'setCurrentTime'"));
      expect(vimeoHtml, contains('window.siCehatSeekBy'));
    });

    testWidgets('VideoSeekControlBar invokes backward/forward callbacks and fits 360px at 1.3x', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final events = <int>[];
      String? feedback;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => VideoSeekControlBar(
                stepSeconds: 10,
                feedbackText: feedback,
                onBackward: () {
                  events.add(-10);
                  setState(() => feedback = '-10 detik');
                },
                onForward: () {
                  events.add(10);
                  setState(() => feedback = '+10 detik');
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.replay_10_rounded), findsOneWidget);
      expect(find.byIcon(Icons.forward_10_rounded), findsOneWidget);
      expect(find.text('-10d'), findsOneWidget);
      expect(find.text('+10d'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Mundur 10 Detik'));
      await tester.pumpAndSettle();
      expect(events, [-10]);
      expect(find.text('-10 detik'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Maju 10 Detik'));
      await tester.pumpAndSettle();
      expect(events, [-10, 10]);
      expect(find.text('+10 detik'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
