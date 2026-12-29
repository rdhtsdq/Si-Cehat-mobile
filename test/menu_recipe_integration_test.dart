import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si_cehat_mobile/core/api/api_client.dart';
import 'package:si_cehat_mobile/core/api/api_constants.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/data/models/recipe_model.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/menu/menu_catalog_screen.dart';

class _FakeRecipesApiClient extends ApiClient {
  final Map<String, dynamic> recipesPayload;
  final List<Map<String, String>?> recordedQueries = [];

  _FakeRecipesApiClient(this.recipesPayload) : super.forTesting();

  @override
  Future<ApiResponse> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    recordedQueries.add(queryParams);
    if (path == '/api/recipes') {
      final all = (recipesPayload['recipes'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final cat = queryParams?['category']?.toLowerCase();
      final search = queryParams?['search']?.toLowerCase();
      final filtered = all.where((r) {
        final matchCat =
            cat == null || (r['category']?.toString().toLowerCase() == cat);
        final matchSearch = search == null ||
            (r['title']?.toString().toLowerCase().contains(search) ?? false);
        return matchCat && matchSearch;
      }).toList();
      return ApiResponse.success({'recipes': filtered, 'total': filtered.length});
    }
    return ApiResponse.failure('Not found', statusCode: 404);
  }
}

Map<String, dynamic> _sampleCmsRecipesPayload() => {
      'recipes': [
        {
          'id': 'cms-1',
          'title': 'Papeda Ikan Kuah Kuning',
          'category': 'makanan',
          'description': 'Makanan khas Papua dan Maluku kaya protein ikan.',
          'caloriesKkal': 320,
          'carbsGram': 48,
          'proteinGram': 25,
          'fatGram': 4,
          'fiberGram': 1,
          'sugarGram': 2,
          'ingredients': ['60 gr tepung sagu', '100 gr ikan tongkol'],
          'instructions': ['Masak kuah kuning', 'Sajikan bersama papeda'],
        },
        {
          'id': 'cms-2',
          'title': 'Bajigur Rendah Gula',
          'category': 'minuman',
          'description': 'Minuman khas Sunda hangat rendah gula.',
          'caloriesKkal': 110,
          'carbsGram': 9,
          'proteinGram': 2,
          'fatGram': 8,
          'fiberGram': 0,
          'sugarGram': 5,
          'ingredients': ['Jahe segar', 'Santan encer'],
          'instructions': ['Rebus jahe dan santan'],
        },
        {
          'id': 'cms-3',
          'title': 'Klepon Modifikasi Rendah Gula',
          'category': 'camilan',
          'description': 'Kue tradisional rendah gula dengan kelapa kukus.',
          'caloriesKkal': 150,
          'carbsGram': 29,
          'proteinGram': 2,
          'fatGram': 3,
          'fiberGram': 1,
          'sugarGram': 5,
          'ingredients': ['Tepung ketan', 'Gula aren sedikit'],
          'instructions': ['Bentuk bola kecil lalu rebus'],
        },
      ],
      'total': 3,
    };

void main() {
  test('RecipeModel normalizes cemilan and camilan consistently', () {
    expect(RecipeModel.normalizeCategory('Cemilan'), 'camilan');
    expect(RecipeModel.normalizeCategory('camilan'), 'camilan');
    expect(RecipeModel.normalizeCategory('Makanan'), 'makanan');

    final parsed = RecipeModel.fromJson({
      'id': 'r1',
      'title': 'Pisang Kukus',
      'category': 'cemilan',
    });
    expect(parsed.category, 'camilan');
  });

  test('RecipeModel.resolvedImageUrl resolves relative server media paths for production', () {
    final relativeRecipe = RecipeModel.fromJson({
      'id': 'r-rel',
      'title': 'Sayur Asem',
      'category': 'makanan',
      'imageUrl': '/api/media/education/thumbnails/sayur-asem.png',
    });
    final expectedOrigin = ApiConstants.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    expect(
      relativeRecipe.resolvedImageUrl,
      '$expectedOrigin/api/media/education/thumbnails/sayur-asem.png',
    );

    final absoluteRecipe = RecipeModel.fromJson({
      'id': 'r-abs',
      'title': 'Pepes Ikan',
      'category': 'makanan',
      'imageUrl': 'https://cdn.example.com/pepes.jpg',
    });
    expect(absoluteRecipe.resolvedImageUrl, 'https://cdn.example.com/pepes.jpg');
  });

  test('EducationProvider syncs CMS recipes, matches Camilan, and never wipes catalog on 0-result search', () async {
    final fakeApi = _FakeRecipesApiClient(_sampleCmsRecipesPayload());
    final provider = EducationProvider(apiClient: fakeApi, autoLoad: false);

    await provider.fetchRecipes();
    expect(provider.isOnlineSynced, isTrue);
    expect(provider.allRecipes.length, 3);

    // Filter by Camilan must match backend 'camilan' recipes
    provider.setRecipeCategory('Camilan');
    expect(provider.filteredRecipes.map((r) => r.name), [
      'Klepon Modifikasi Rendah Gula',
    ]);

    // Legacy 'Cemilan' filter still matches backend 'camilan' recipes
    provider.setRecipeCategory('Cemilan');
    expect(provider.filteredRecipes.map((r) => r.name), [
      'Klepon Modifikasi Rendah Gula',
    ]);

    // Submitting a search with 0 server matches must NOT wipe allRecipes
    provider.setRecipeCategory('Semua');
    provider.setSearchQuery('tidak-ada-menu-ini');
    await provider.fetchRecipes(search: 'tidak-ada-menu-ini');
    expect(provider.filteredRecipes, isEmpty);

    // Clearing search immediately restores the catalog
    provider.setSearchQuery('');
    expect(provider.filteredRecipes.length, 3);
  });

  testWidgets('MenuCatalogScreen displays CMS Resep Sehat and filters Camilan properly', (tester) async {
    final fakeApi = _FakeRecipesApiClient(_sampleCmsRecipesPayload());
    final eduProv = EducationProvider(apiClient: fakeApi, autoLoad: false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          educationProvider.overrideWith((ref) => eduProv),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MenuCatalogScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Resep Sehat connection header & CMS items are shown
    expect(find.text('Resep Sehat'), findsOneWidget);
    expect(find.textContaining('Resep Sehat'), findsWidgets);
    expect(find.text('Papeda Ikan Kuah Kuning'), findsOneWidget);
    expect(find.text('Klepon Modifikasi Rendah Gula'), findsOneWidget);

    // Tap Camilan chip -> shows Klepon Modifikasi Rendah Gula
    final camilanChip = find.widgetWithText(FilterChip, 'Camilan');
    expect(camilanChip, findsOneWidget);
    await tester.tap(camilanChip);
    await tester.pumpAndSettle();

    expect(find.text('Klepon Modifikasi Rendah Gula'), findsOneWidget);
    expect(find.text('Papeda Ikan Kuah Kuning'), findsNothing);

    // Search miss then clear restores Camilan list
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada menu pada kategori ini'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Klepon Modifikasi Rendah Gula'), findsOneWidget);
  });
}
