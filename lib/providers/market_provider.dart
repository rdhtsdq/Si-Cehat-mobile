import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/food_assets.dart';
import '../data/local_market_catalog.dart';
import '../data/models/market_model.dart';
import '../data/models/recipe_model.dart';

/// State manager for the simulated Mini Market & Dapur Saya (Pantry) module.
class MarketProvider extends ChangeNotifier {
  static const String _budgetKey = 'mini_market_budget_limit';
  static const String _cartKey = 'mini_market_cart';
  static const String _historyKey = 'mini_market_history';
  static const String _pantryKey = 'mini_market_pantry';
  static const String _simulatorNoticeDismissedKey =
      'mini_market_simulator_notice_dismissed';

  static const int defaultBudget = 150000;
  static const int minBudget = 10000;
  static const int maxBudget = 2000000;

  int _budgetLimit = defaultBudget;
  final Map<String, int> _cart = {};
  final Map<String, int> _pantry = {};
  final List<MarketOrder> _history = [];
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  RecipeModel? _selectedRecipeFilter;
  Set<String> _selectedRecipeProductIds = {};
  bool _simulatorNoticeDismissed = false;
  bool _isLoaded = false;

  int get budgetLimit => _budgetLimit;
  Map<String, int> get cart => Map.unmodifiable(_cart);
  Map<String, int> get pantry => Map.unmodifiable(_pantry);
  List<MarketOrder> get history => List.unmodifiable(_history);
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  RecipeModel? get selectedRecipeFilter => _selectedRecipeFilter;
  bool get isSimulatorNoticeDismissed => _simulatorNoticeDismissed;
  bool get isLoaded => _isLoaded;

  List<MarketProduct> get allProducts => localMarketCatalog;
  List<MarketBundlePreset> get bundlePresets => localMarketBundles;

  MarketProduct? productById(String id) => localMarketCatalogById[id];

  int bundlePrice(MarketBundlePreset bundle) {
    return bundle.productIds.fold<int>(
      0,
      (sum, id) => sum + (localMarketCatalogById[id]?.price ?? 0),
    );
  }

  List<MarketProduct> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return localMarketCatalog.where((product) {
      final matchesRecipe =
          _selectedRecipeFilter == null ||
          _selectedRecipeProductIds.contains(product.id);
      final matchesCategory =
          _selectedCategory == 'Semua' || product.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.shelfSpot.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesRecipe && matchesCategory && matchesQuery;
    }).toList();
  }

  /// Resolves all Mini Market catalog product IDs used by [recipe].
  List<String> productIdsForRecipe(RecipeModel recipe) {
    final result = <String>[];
    final seen = <String>{};
    for (final id in FoodAssets.resolveIdsFromIngredients(recipe.ingredients)) {
      final marketId = FoodAssets.toMarketProductId(id);
      if (marketId != null &&
          localMarketCatalogById.containsKey(marketId) &&
          seen.add(marketId)) {
        result.add(marketId);
      }
    }
    if (result.isEmpty) {
      final fallbackId = FoodAssets.toMarketProductId(
        FoodAssets.resolveId(recipe.name),
      );
      if (fallbackId != null && localMarketCatalogById.containsKey(fallbackId)) {
        result.add(fallbackId);
      }
    }
    return result;
  }

  void filterByRecipe(RecipeModel? recipe) {
    if (recipe == null || _selectedRecipeFilter?.id == recipe.id) {
      clearRecipeFilter();
      return;
    }
    _selectedRecipeFilter = recipe;
    _selectedRecipeProductIds = productIdsForRecipe(recipe).toSet();
    _selectedCategory = 'Semua';
    notifyListeners();
  }

  void clearRecipeFilter() {
    if (_selectedRecipeFilter == null && _selectedRecipeProductIds.isEmpty) {
      return;
    }
    _selectedRecipeFilter = null;
    _selectedRecipeProductIds = {};
    notifyListeners();
  }

  List<MarketCartEntry> get cartEntries {
    final entries = <MarketCartEntry>[];
    for (final entry in _cart.entries) {
      if (entry.value <= 0) continue;
      final product = localMarketCatalogById[entry.key];
      if (product != null) {
        entries.add(MarketCartEntry(product: product, quantity: entry.value));
      }
    }
    return entries;
  }

  List<MarketPantryEntry> get pantryEntries {
    final entries = <MarketPantryEntry>[];
    for (final entry in _pantry.entries) {
      if (entry.value <= 0) continue;
      final product = localMarketCatalogById[entry.key];
      if (product != null) {
        entries.add(MarketPantryEntry(product: product, quantity: entry.value));
      }
    }
    return entries;
  }

  int get cartItemCount =>
      _cart.values.fold<int>(0, (sum, qty) => sum + (qty > 0 ? qty : 0));

  int get pantryItemCount =>
      _pantry.values.fold<int>(0, (sum, qty) => sum + (qty > 0 ? qty : 0));

  int get pantryUniqueCount =>
      _pantry.values.where((qty) => qty > 0).length;

  int get cartTotal =>
      cartEntries.fold<int>(0, (sum, entry) => sum + entry.subtotal);

  int get budgetRemaining => math.max(0, _budgetLimit - cartTotal);

  int get overBudgetAmount => math.max(0, cartTotal - _budgetLimit);

  bool get isOverBudget => cartTotal > _budgetLimit;

  double get budgetProgress {
    if (_budgetLimit <= 0) return 0;
    return (cartTotal / _budgetLimit).clamp(0.0, 1.0);
  }

  int quantityOf(String productId) => _cart[productId] ?? 0;

  int pantryQuantityOf(String productId) => _pantry[productId] ?? 0;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedBudget = prefs.getInt(_budgetKey);
      if (savedBudget != null) {
        _budgetLimit = savedBudget.clamp(minBudget, maxBudget);
      }

      _simulatorNoticeDismissed =
          prefs.getBool(_simulatorNoticeDismissedKey) ?? false;

      _cart.clear();
      _decodeQuantityMap(prefs.getString(_cartKey), _cart);

      _pantry.clear();
      _decodeQuantityMap(prefs.getString(_pantryKey), _pantry);

      _history.clear();
      final rawHistory = prefs.getStringList(_historyKey) ?? const <String>[];
      for (final item in rawHistory) {
        try {
          final decoded = jsonDecode(item);
          if (decoded is Map) {
            _history.add(
              MarketOrder.fromJson(Map<String, dynamic>.from(decoded)),
            );
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('[MarketProvider] load failed: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  void _decodeQuantityMap(String? raw, Map<String, int> target) {
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        decoded.forEach((key, value) {
          final qty = (value as num?)?.toInt() ?? 0;
          if (qty > 0) {
            target[key.toString()] = qty.clamp(1, 99);
          }
        });
      }
    } catch (_) {}
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setBudget(int limit) async {
    _budgetLimit = limit.clamp(minBudget, maxBudget);
    notifyListeners();
    await _persistBudget();
  }

  Future<void> setSimulatorNoticeDismissed(bool dismissed) async {
    if (_simulatorNoticeDismissed == dismissed) return;
    _simulatorNoticeDismissed = dismissed;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_simulatorNoticeDismissedKey, dismissed);
    } catch (e) {
      debugPrint('[MarketProvider] persist simulator notice failed: $e');
    }
  }

  Future<void> addToCart(String productId, {int qty = 1}) async {
    if (qty <= 0 || !localMarketCatalogById.containsKey(productId)) return;
    final current = _cart[productId] ?? 0;
    final next = math.min(99, current + qty);
    if (next == current) return;
    _cart[productId] = next;
    notifyListeners();
    await _persistCart();
  }

  Future<void> decrementFromCart(String productId) async {
    final current = _cart[productId] ?? 0;
    if (current <= 0) return;
    if (current == 1) {
      _cart.remove(productId);
    } else {
      _cart[productId] = current - 1;
    }
    notifyListeners();
    await _persistCart();
  }

  Future<void> clearCart() async {
    if (_cart.isEmpty) return;
    _cart.clear();
    notifyListeners();
    await _persistCart();
  }

  Future<void> restoreCartSnapshot(Map<String, int> snapshot) async {
    _cart
      ..clear()
      ..addAll(snapshot);
    notifyListeners();
    await _persistCart();
  }

  /// Adds all products in a curated [bundle] into the shopping cart.
  Future<int> applyBundle(MarketBundlePreset bundle) async {
    var added = 0;
    for (final productId in bundle.productIds) {
      if (!localMarketCatalogById.containsKey(productId)) continue;
      final current = _cart[productId] ?? 0;
      if (current < 99) {
        _cart[productId] = current + 1;
        added++;
      }
    }
    if (added > 0) {
      notifyListeners();
      await _persistCart();
    }
    return added;
  }

  /// Re-adds items from a past simulated [order] back into the active cart.
  Future<int> reorderOrder(MarketOrder order) async {
    var added = 0;
    for (final line in order.items) {
      if (!localMarketCatalogById.containsKey(line.productId)) continue;
      final current = _cart[line.productId] ?? 0;
      final next = math.min(99, current + line.quantity);
      if (next > current) {
        _cart[line.productId] = next;
        added += next - current;
      }
    }
    if (added > 0) {
      notifyListeners();
      await _persistCart();
    }
    return added;
  }

  /// Resolves recipe ingredients into known Mini Market products and adds them
  /// to the cart. Returns how many unique products were added.
  Future<({int addedCount, List<String> matchedIds})>
  addRecipeIngredientsToCart(Iterable<String> ingredients) async {
    final recognized = <String>[];
    final seen = <String>{};
    for (final id in FoodAssets.resolveIdsFromIngredients(ingredients)) {
      final marketId = FoodAssets.toMarketProductId(id);
      if (marketId != null &&
          localMarketCatalogById.containsKey(marketId) &&
          seen.add(marketId)) {
        recognized.add(marketId);
      }
    }

    var added = 0;
    for (final id in recognized) {
      final current = _cart[id] ?? 0;
      if (current < 99) {
        _cart[id] = current + 1;
        added++;
      }
    }
    if (added > 0) {
      notifyListeners();
      await _persistCart();
    }
    return (addedCount: added, matchedIds: recognized);
  }

  Future<void> addToPantry(String productId, {int qty = 1}) async {
    if (qty <= 0 || !localMarketCatalogById.containsKey(productId)) return;
    final current = _pantry[productId] ?? 0;
    final next = math.min(99, current + qty);
    if (next == current) return;
    _pantry[productId] = next;
    notifyListeners();
    await _persistPantry();
  }

  Future<void> decrementFromPantry(String productId) async {
    final current = _pantry[productId] ?? 0;
    if (current <= 0) return;
    if (current == 1) {
      _pantry.remove(productId);
    } else {
      _pantry[productId] = current - 1;
    }
    notifyListeners();
    await _persistPantry();
  }

  Future<void> removeFromPantry(String productId) async {
    if (!_pantry.containsKey(productId)) return;
    _pantry.remove(productId);
    notifyListeners();
    await _persistPantry();
  }

  Future<void> clearPantry() async {
    if (_pantry.isEmpty) return;
    _pantry.clear();
    notifyListeners();
    await _persistPantry();
  }

  /// Completes simulated checkout: records the order in history and moves
  /// purchased ingredients directly into Dapur Saya (Pantry).
  Future<({bool ok, String message})> checkout() async {
    final entries = cartEntries;
    if (entries.isEmpty) {
      return (ok: false, message: 'Keranjang belanja masih kosong.');
    }

    final total = cartTotal;
    if (total > _budgetLimit) {
      return (
        ok: false,
        message: 'Total belanja melebihi anggaran aktif keluarga.',
      );
    }

    final order = MarketOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      items: entries
          .map(
            (e) => MarketOrderLine(
              productId: e.product.id,
              name: e.product.name,
              quantity: e.quantity,
              unitPrice: e.product.price,
            ),
          )
          .toList(),
      totalPrice: total,
      budgetAtPurchase: _budgetLimit,
    );

    _history.insert(0, order);
    if (_history.length > 30) {
      _history.removeRange(30, _history.length);
    }

    for (final entry in entries) {
      final current = _pantry[entry.product.id] ?? 0;
      _pantry[entry.product.id] = math.min(99, current + entry.quantity);
    }

    _cart.clear();
    notifyListeners();

    await _persistCart();
    await _persistPantry();
    await _persistHistory();
    return (
      ok: true,
      message: 'Belanja berhasil disimpan ke Dapur Saya & riwayat.',
    );
  }

  Future<void> clearHistory() async {
    if (_history.isEmpty) return;
    _history.clear();
    notifyListeners();
    await _persistHistory();
  }

  /// Ranks [recipes] by how well they match current Dapur Saya (Pantry) stock.
  List<MarketRecipeMatch> matchRecipes(List<RecipeModel> recipes) {
    final owned = _pantry.entries
        .where((e) => e.value > 0)
        .map((e) => e.key)
        .toSet();
    if (owned.isEmpty) return const [];

    final matches = <MarketRecipeMatch>[];
    for (final recipe in recipes) {
      final neededSet = <String>{};
      final needed = <String>[];
      for (final id in FoodAssets.resolveIdsFromIngredients(recipe.ingredients)) {
        final marketId = FoodAssets.toMarketProductId(id);
        if (marketId != null &&
            localMarketCatalogById.containsKey(marketId) &&
            neededSet.add(marketId)) {
          needed.add(marketId);
        }
      }
      if (needed.isEmpty) {
        final fallbackId = FoodAssets.toMarketProductId(
          FoodAssets.resolveId(recipe.name),
        );
        if (fallbackId != null && localMarketCatalogById.containsKey(fallbackId)) {
          needed.add(fallbackId);
        }
      }
      if (needed.isEmpty) continue;

      final matchedIds = needed.where(owned.contains).toList();
      if (matchedIds.isEmpty) continue;

      final missingIds = needed.where((id) => !owned.contains(id)).toList();
      matches.add(
        MarketRecipeMatch(
          recipe: recipe,
          matchedProductIds: matchedIds,
          missingProductIds: missingIds,
        ),
      );
    }

    matches.sort((a, b) {
      if (a.isReady != b.isReady) return a.isReady ? -1 : 1;
      final ratioCmp = b.coverageRatio.compareTo(a.coverageRatio);
      if (ratioCmp != 0) return ratioCmp;
      return b.matchedProductIds.length.compareTo(a.matchedProductIds.length);
    });
    return matches;
  }

  /// Returns recipes that use [productId] either in their ingredients or title.
  List<RecipeModel> recipesUsingProduct(
    String productId,
    List<RecipeModel> recipes,
  ) {
    return recipes.where((recipe) {
      final ids = FoodAssets.resolveIdsFromIngredients(recipe.ingredients)
          .map(FoodAssets.toMarketProductId);
      if (ids.contains(productId)) return true;
      return FoodAssets.toMarketProductId(FoodAssets.resolveId(recipe.name)) ==
          productId;
    }).toList();
  }

  Future<void> _persistBudget() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_budgetKey, _budgetLimit);
    } catch (e) {
      debugPrint('[MarketProvider] persistBudget failed: $e');
    }
  }

  Future<void> _persistCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cartKey, jsonEncode(_cart));
    } catch (e) {
      debugPrint('[MarketProvider] persistCart failed: $e');
    }
  }

  Future<void> _persistPantry() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pantryKey, jsonEncode(_pantry));
    } catch (e) {
      debugPrint('[MarketProvider] persistPantry failed: $e');
    }
  }

  Future<void> _persistHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _history.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(_historyKey, encoded);
    } catch (e) {
      debugPrint('[MarketProvider] persistHistory failed: $e');
    }
  }
}
