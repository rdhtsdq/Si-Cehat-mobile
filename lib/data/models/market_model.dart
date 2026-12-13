import 'recipe_model.dart';

/// Product item available in the simulated Si Cehat Mini Market.
class MarketProduct {
  final String id;
  final String name;
  final String category;
  final String shelfSpot;
  final String unit;
  final int price;
  final String nutritionHint;
  final String storageTip;

  const MarketProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.shelfSpot,
    required this.unit,
    required this.price,
    required this.nutritionHint,
    this.storageTip = 'Simpan di tempat bersih dan sejuk agar tetap segar.',
  });
}

/// Active item inside the Mini Market shopping cart.
class MarketCartEntry {
  final MarketProduct product;
  final int quantity;

  const MarketCartEntry({required this.product, required this.quantity});

  int get subtotal => product.price * quantity;
}

/// Ingredient currently stocked inside the user's Dapur Saya (Pantry).
class MarketPantryEntry {
  final MarketProduct product;
  final int quantity;

  const MarketPantryEntry({required this.product, required this.quantity});
}

/// Curated quick-add shopping bundle for common family nutrition needs.
class MarketBundlePreset {
  final String id;
  final String title;
  final String subtitle;
  final List<String> productIds;

  const MarketBundlePreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.productIds,
  });
}

/// Recipe recommendation ranked against current Dapur Saya (Pantry) stock.
class MarketRecipeMatch {
  final RecipeModel recipe;
  final List<String> matchedProductIds;
  final List<String> missingProductIds;

  const MarketRecipeMatch({
    required this.recipe,
    required this.matchedProductIds,
    required this.missingProductIds,
  });

  int get totalRecognizedIngredients =>
      matchedProductIds.length + missingProductIds.length;

  bool get isReady =>
      matchedProductIds.isNotEmpty && missingProductIds.isEmpty;

  double get coverageRatio => totalRecognizedIngredients == 0
      ? 0
      : matchedProductIds.length / totalRecognizedIngredients;
}

/// Line item snapshot stored inside a simulated checkout record.
class MarketOrderLine {
  final String productId;
  final String name;
  final int quantity;
  final int unitPrice;

  const MarketOrderLine({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  int get subtotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory MarketOrderLine.fromJson(Map<String, dynamic> json) {
    return MarketOrderLine(
      productId: json['productId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Completed simulated Mini Market shopping record.
class MarketOrder {
  final String id;
  final DateTime createdAt;
  final List<MarketOrderLine> items;
  final int totalPrice;
  final int budgetAtPurchase;

  const MarketOrder({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.totalPrice,
    required this.budgetAtPurchase,
  });

  int get totalItemCount => items.fold<int>(0, (sum, line) => sum + line.quantity);

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'items': items.map((e) => e.toJson()).toList(),
    'totalPrice': totalPrice,
    'budgetAtPurchase': budgetAtPurchase,
  };

  factory MarketOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => MarketOrderLine.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <MarketOrderLine>[];

    return MarketOrder(
      id: json['id']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      items: parsedItems,
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      budgetAtPurchase: (json['budgetAtPurchase'] as num?)?.toInt() ?? 0,
    );
  }
}
