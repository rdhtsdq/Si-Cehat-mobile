import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/constants/food_assets.dart';
import 'package:si_cehat_mobile/core/database/seed_data.dart';
import 'package:si_cehat_mobile/data/local_market_catalog.dart';
import 'package:si_cehat_mobile/providers/market_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('every catalog product and bundled food asset resolves to an existing file', () {
    expect(FoodAssets.byId.length, 246);
    for (final entry in FoodAssets.byId.entries) {
      expect(
        File(entry.value).existsSync(),
        isTrue,
        reason: 'Missing bundled asset file for ${entry.key}: ${entry.value}',
      );
    }
    for (final product in localMarketCatalog) {
      final resolved = FoodAssets.resolvePath(product.id);
      expect(resolved, isNotNull, reason: 'Missing asset for ${product.id}');
    }
    expect(FoodAssets.resolvePath('Sayur Asem'), FoodAssets.byId['corn']);
    expect(FoodAssets.resolvePath('Pepes Ikan'), FoodAssets.byId['fish']);
    expect(FoodAssets.resolvePath('Pisang Barangan'), FoodAssets.byId['banana']);
    expect(FoodAssets.resolveId('Sawi Hijau'), 'greens');
    expect(FoodAssets.resolveId('Sawi Putih'), 'cabbage');

    // Specific newly added Indonesian botanical food icons
    expect(FoodAssets.resolveId('Ikan Kembung Bakar'), 'ikan_kembung');
    expect(FoodAssets.resolveId('Ikan Lele Panggang'), 'ikan_lele');
    expect(FoodAssets.resolveId('Nasi Merah'), 'nasi_merah');
    expect(FoodAssets.resolveId('Pepaya Segar Potong'), 'pepaya');
    expect(FoodAssets.resolveId('Alpukat'), 'alpukat');
    expect(FoodAssets.resolveId('Daging Sapi'), 'daging_sapi');
    expect(FoodAssets.resolveId('Cumi-cumi'), 'cumi_cumi');
    expect(FoodAssets.resolveId('Labu Kuning'), 'labu_kuning');
    expect(FoodAssets.resolveId('Lontong Sayur'), 'lontong');
    expect(FoodAssets.resolveId('Santan Kelapa'), 'santan');
    expect(FoodAssets.resolveId('Daun Kelor'), 'daun_kelor');
    expect(FoodAssets.toMarketProductId('ikan_kembung'), 'ikan_kembung');
    expect(FoodAssets.toMarketProductId('ikan_tongkol'), 'fish');
    expect(FoodAssets.toMarketProductId('nasi_merah'), 'nasi_merah');
    expect(FoodAssets.toMarketProductId('nasi_kuning'), 'rice');
    expect(localMarketCatalog.length, greaterThanOrEqualTo(55));

    final ingredientIds = FoodAssets.resolveIdsFromIngredients([
      'Ikan nila/kembung 1 ekor segar',
      'Tomat 1 buah diiris',
      'Bawang putih 2 siung',
      'Tomat ceri tambahan',
    ]);
    expect(ingredientIds, ['ikan_kembung', 'tomato', 'garlic']);
  });

  test('cart operations, filtering, and budget calculation work', () async {
    final provider = MarketProvider();
    await provider.load();

    expect(provider.budgetLimit, MarketProvider.defaultBudget);
    expect(provider.cartItemCount, 0);

    await provider.addToCart('carrot'); // 4000
    await provider.addToCart('carrot'); // 4000
    await provider.addToCart('egg'); // 26000

    expect(provider.cartItemCount, 3);
    expect(provider.cartTotal, 34000);
    expect(provider.budgetRemaining, 116000);
    expect(provider.isOverBudget, isFalse);

    await provider.decrementFromCart('carrot');
    expect(provider.quantityOf('carrot'), 1);
    expect(provider.cartTotal, 30000);

    provider.setCategory('Buah');
    expect(provider.filteredProducts.every((p) => p.category == 'Buah'), isTrue);

    provider.setCategory('Semua');
    provider.setSearchQuery('tempe');
    expect(provider.filteredProducts.length, 1);
    expect(provider.filteredProducts.first.id, 'tempe');
  });

  test('checkout persists orders and moves items into Dapur Saya pantry', () async {
    final provider = MarketProvider();
    await provider.load();

    await provider.setBudget(20000);
    await provider.addToCart('chicken'); // 32000

    expect(provider.isOverBudget, isTrue);
    final blocked = await provider.checkout();
    expect(blocked.ok, isFalse);
    expect(provider.history, isEmpty);
    expect(provider.pantryEntries, isEmpty);

    await provider.setBudget(100000);
    final success = await provider.checkout();
    expect(success.ok, isTrue);
    expect(provider.cartItemCount, 0);
    expect(provider.history.length, 1);
    expect(provider.history.first.totalPrice, 32000);
    expect(provider.pantryQuantityOf('chicken'), 1);

    // Reload into a fresh provider instance to verify SharedPreferences persistence.
    final reloaded = MarketProvider();
    await reloaded.load();
    expect(reloaded.budgetLimit, 100000);
    expect(reloaded.history.length, 1);
    expect(reloaded.history.first.items.first.productId, 'chicken');
    expect(reloaded.pantryQuantityOf('chicken'), 1);

    // Reorder from history refills the cart.
    final reordered = await reloaded.reorderOrder(reloaded.history.first);
    expect(reordered, 1);
    expect(reloaded.quantityOf('chicken'), 1);
  });

  test('bundles, recipe ingredient import, and pantry recipe matching work', () async {
    final provider = MarketProvider();
    await provider.load();

    // Apply a curated preset bundle.
    final bundle = provider.bundlePresets.first;
    final addedBundle = await provider.applyBundle(bundle);
    expect(addedBundle, bundle.productIds.length);
    expect(provider.cartItemCount, bundle.productIds.length);

    await provider.clearCart();

    // Add ingredients from SeedData Pepes Ikan recipe.
    final pepesIkan = SeedData.initialRecipes.firstWhere(
      (r) => r.id == 'rec_pepes_ikan',
    );
    final imported = await provider.addRecipeIngredientsToCart(
      pepesIkan.ingredients,
    );
    expect(imported.addedCount, greaterThan(0));
    expect(imported.matchedIds, contains('ikan_kembung'));
    expect(imported.matchedIds, contains('kemangi'));

    // Recipe-based Etalase filter narrows catalog to recipe ingredients.
    provider.filterByRecipe(pepesIkan);
    expect(provider.selectedRecipeFilter?.id, 'rec_pepes_ikan');
    expect(
      provider.filteredProducts.any((p) => p.id == 'ikan_kembung'),
      isTrue,
    );
    provider.clearRecipeFilter();
    expect(provider.selectedRecipeFilter, isNull);

    // Stock pantry with ikan_kembung and tomato, verify recipe recommendation ranks Pepes Ikan.
    await provider.addToPantry('ikan_kembung');
    await provider.addToPantry('tomato');
    await provider.addToPantry('onion');

    final matches = provider.matchRecipes(SeedData.initialRecipes);
    expect(matches, isNotEmpty);
    expect(matches.any((m) => m.recipe.id == 'rec_pepes_ikan'), isTrue);

    await provider.decrementFromPantry('tomato');
    expect(provider.pantryQuantityOf('tomato'), 0);
    await provider.clearPantry();
    expect(provider.pantryEntries, isEmpty);
  });
}
