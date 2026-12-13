import 'package:flutter/material.dart';
import 'colors.dart';

/// Registry and resolver for food illustrations extracted from the Si Cehat web app.
class FoodAssets {
  const FoodAssets._();

  static const String _dir = 'assets/foods';

  /// All 28 bundled food asset paths keyed by canonical food ID.
  static const Map<String, String> byId = {
    // 16 WebP illustrations from ART
    'apple': '$_dir/apple.webp',
    'banana': '$_dir/banana.webp',
    'broccoli': '$_dir/broccoli.webp',
    'carrot': '$_dir/carrot.webp',
    'chicken': '$_dir/chicken.webp',
    'corn': '$_dir/corn.webp',
    'egg': '$_dir/egg.webp',
    'fish': '$_dir/fish.webp',
    'milk': '$_dir/milk.webp',
    'potato': '$_dir/potato.webp',
    'rice': '$_dir/rice.webp',
    'spinach': '$_dir/spinach.webp',
    'strawberry': '$_dir/strawberry.webp',
    'tempe': '$_dir/tempe.webp',
    'tofu': '$_dir/tofu.webp',
    'tomato': '$_dir/tomato.webp',

    // 12 PNG illustrations converted from ASSET_SVGS
    'cabbage': '$_dir/cabbage.png',
    'cheese': '$_dir/cheese.png',
    'chili': '$_dir/chili.png',
    'cucumber': '$_dir/cucumber.png',
    'garlic': '$_dir/garlic.png',
    'greens': '$_dir/greens.png',
    'mushroom': '$_dir/mushroom.png',
    'noodlepack': '$_dir/noodlepack.png',
    'oil': '$_dir/oil.png',
    'onion': '$_dir/onion.png',
    'pack': '$_dir/pack.png',
    'shrimp': '$_dir/shrimp.png',
  };

  /// Keyword-to-asset lookup ordered from specific phrases to general terms.
  static const List<MapEntry<String, String>> _keywordToId = [
    MapEntry('bawang putih', 'garlic'),
    MapEntry('bawang merah', 'onion'),
    MapEntry('sawi putih', 'cabbage'),
    MapEntry('sawi hijau', 'greens'),
    MapEntry('sayur asem', 'corn'),
    MapEntry('nasi tutuk', 'rice'),
    MapEntry('pecel lele', 'fish'),
    MapEntry('mie telur', 'noodlepack'),
    MapEntry('ikan', 'fish'),
    MapEntry('lele', 'fish'),
    MapEntry('kembung', 'fish'),
    MapEntry('nila', 'fish'),
    MapEntry('salmon', 'fish'),
    MapEntry('tuna', 'fish'),
    MapEntry('sarden', 'fish'),
    MapEntry('pepes', 'fish'),
    MapEntry('udang', 'shrimp'),
    MapEntry('ayam', 'chicken'),
    MapEntry('nugget', 'chicken'),
    MapEntry('soto', 'chicken'),
    MapEntry('telur', 'egg'),
    MapEntry('omelet', 'egg'),
    MapEntry('dadar', 'egg'),
    MapEntry('tempe', 'tempe'),
    MapEntry('tahu', 'tofu'),
    MapEntry('beras', 'rice'),
    MapEntry('nasi', 'rice'),
    MapEntry('bubur', 'rice'),
    MapEntry('lontong', 'rice'),
    MapEntry('mie', 'noodlepack'),
    MapEntry('bihun', 'noodlepack'),
    MapEntry('pasta', 'noodlepack'),
    MapEntry('wortel', 'carrot'),
    MapEntry('brokoli', 'broccoli'),
    MapEntry('bayam', 'spinach'),
    MapEntry('kangkung', 'spinach'),
    MapEntry('tomat', 'tomato'),
    MapEntry('kentang', 'potato'),
    MapEntry('perkedel', 'potato'),
    MapEntry('jagung', 'corn'),
    MapEntry('pisang', 'banana'),
    MapEntry('stroberi', 'strawberry'),
    MapEntry('berry', 'strawberry'),
    MapEntry('apel', 'apple'),
    MapEntry('pepaya', 'apple'),
    MapEntry('buah', 'apple'),
    MapEntry('susu', 'milk'),
    MapEntry('yogurt', 'milk'),
    MapEntry('yoghurt', 'milk'),
    MapEntry('keju', 'cheese'),
    MapEntry('jamur', 'mushroom'),
    MapEntry('timun', 'cucumber'),
    MapEntry('lalapan', 'cucumber'),
    MapEntry('salad', 'cucumber'),
    MapEntry('kol', 'cabbage'),
    MapEntry('kubis', 'cabbage'),
    MapEntry('sawi', 'greens'),
    MapEntry('buncis', 'greens'),
    MapEntry('kacang panjang', 'greens'),
    MapEntry('labu', 'greens'),
    MapEntry('cabai', 'chili'),
    MapEntry('cabe', 'chili'),
    MapEntry('sambal', 'chili'),
    MapEntry('minyak', 'oil'),
    MapEntry('bawang', 'onion'),
    MapEntry('garam', 'pack'),
    MapEntry('bumbu', 'pack'),
    MapEntry('rempah', 'pack'),
    MapEntry('sup', 'carrot'),
    MapEntry('sop', 'carrot'),
    MapEntry('sayur', 'greens'),
    MapEntry('piring', 'rice'),
    MapEntry('gizi', 'broccoli'),
    MapEntry('makan', 'rice'),
  ];

  /// Returns a canonical food asset ID for an ID or free-text food/recipe name.
  static String? resolveId(String? idOrName) {
    if (idOrName == null) return null;
    final normalized = idOrName.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    if (byId.containsKey(normalized)) return normalized;

    for (final entry in _keywordToId) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Returns an asset path for a canonical ID or free-text food/recipe title.
  static String? resolvePath(String? idOrName) {
    final id = resolveId(idOrName);
    return id == null ? null : byId[id];
  }

  /// Extracts unique canonical food IDs recognized from a list of recipe
  /// ingredient lines (preserving encounter order).
  static List<String> resolveIdsFromIngredients(Iterable<String> ingredients) {
    final ids = <String>[];
    final seen = <String>{};
    for (final raw in ingredients) {
      final id = resolveId(raw);
      if (id != null && seen.add(id)) {
        ids.add(id);
      }
    }
    return ids;
  }
}

/// Displays a bundled food illustration with graceful fallback to an emoji or icon.
class FoodAssetImage extends StatelessWidget {
  final String? foodIdOrName;
  final double size;
  final String? fallbackEmoji;
  final IconData fallbackIcon;
  final BoxFit fit;

  const FoodAssetImage({
    super.key,
    required this.foodIdOrName,
    this.size = 56,
    this.fallbackEmoji,
    this.fallbackIcon = Icons.restaurant_outlined,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final path = FoodAssets.resolvePath(foodIdOrName);
    if (path == null) return _buildFallback();

    return Image.asset(
      path,
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    if (fallbackEmoji != null && fallbackEmoji!.trim().isNotEmpty) {
      return Text(
        fallbackEmoji!,
        style: TextStyle(fontSize: size * 0.55),
      );
    }
    return Icon(
      fallbackIcon,
      size: size * 0.52,
      color: AppColors.primary,
    );
  }
}
