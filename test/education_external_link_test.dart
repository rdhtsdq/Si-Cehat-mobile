import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/data/models/education_model.dart';
import 'package:si_cehat_mobile/screens/education/education_detail_screen.dart';

void main() {
  test('EducationModel.fromJson parses externalUrl and relative imageUrl', () {
    final model = EducationModel.fromJson({
      'id': 'edu-ext-1',
      'title': 'Panduan Gizi Seimbang Kemenkes',
      'category': 'artikel',
      'readTimeMinutes': 4,
      'summary': 'Ringkasan panduan gizi seimbang untuk anak.',
      'content': 'Konten lengkap panduan gizi anak.',
      'imageUrl': '/api/media/education/thumbnails/sample.webp',
      'externalUrl': 'https://ayosehat.kemkes.go.id/gizi-seimbang',
    });

    expect(model.hasExternalUrl, isTrue);
    expect(model.externalUrl, 'https://ayosehat.kemkes.go.id/gizi-seimbang');
    expect(model.resolvedImageUrl, contains('/api/media/education/thumbnails/sample.webp'));
  });

  testWidgets('EducationDetailScreen renders clickable external link card cleanly at 360x640 1.3x', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final item = EducationModel(
      id: 'edu-ext-2',
      title: 'Mengenal Gula Tersembunyi pada Minuman Anak',
      type: 'artikel',
      duration: '3 Menit',
      summary: 'Cara membaca label gizi pada kemasan minuman anak.',
      contentBody: 'Perhatikan kandungan gula per takaran saji di balik kemasan.',
      externalUrl: 'https://ayosehat.kemkes.go.id/baca-label-gizi',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: EducationDetailScreen(item: item),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buka Tautan Eksternal'), findsOneWidget);
    expect(find.text('ayosehat.kemkes.go.id'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
