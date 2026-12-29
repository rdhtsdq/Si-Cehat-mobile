# Mini Market Simulator Popup & Resep Sehat Catalog Connection Plan

**Approved Options:** `1A` (Auto popup on first visit with "Jangan tampilkan lagi" + header info trigger) + `2B` (Full Etalase ↔ Resep Sehat CMS integration + expanded 55-item Indonesian recipe ingredient catalog).

## Tasks
1. **Expand `localMarketCatalog` (28 → 55 items) & sync `FoodAssets._marketProductIds`**
   - Files: `lib/data/local_market_catalog.dart`, `lib/core/constants/food_assets.dart`
   - Add 27 high-frequency Resep Sehat ingredients (`labu_siam`, `kacang_panjang`, `buncis`, `labu_kuning`, `daun_kelor`, `daun_melinjo`, `kemangi`, `terong_ungu`, `pepaya`, `alpukat`, `jeruk`, `semangka`, `ikan_kembung`, `ikan_lele`, `ikan_nila`, `daging_sapi`, `oncom`, `telur_puyuh`, `nasi_merah`, `ubi_ungu`, `oat`, `jahe`, `kunyit`, `serai`, `kencur`, `santan`, `madu`, `asam_jawa`, `kayu_manis` — wait: exact 27 items matching bundled `assets/foods/*.webp`).
2. **Add Simulator Notice Persistence & Recipe Filter State in `MarketProvider`**
   - File: `lib/providers/market_provider.dart`
   - Persist `mini_market_simulator_notice_dismissed` in `SharedPreferences`.
   - Add `productIdsForRecipe(RecipeModel)`, `selectedRecipeFilter`, `filterByRecipe(RecipeModel?)`, and `clearRecipeFilter()`.
3. **Add Simulator Popup & Resep Sehat Catalog Bridge in `MiniMarketScreen`**
   - File: `lib/screens/market/mini_market_screen.dart`
   - Auto-show `Info: Mini Market Simulator` dialog on first open (with `"Jangan tampilkan lagi"` checkbox) + header `Info Simulator` icon button & tappable banner.
   - Auto-trigger `educationProvider.fetchRecipes()` when not yet synced.
   - Add `"Belanja dari Resep Sehat"` horizontal card strip with `"Lihat Semua"` → `MenuCatalogScreen`, `"Filter Bahan"`, and `"+ Semua Bahan"` actions + active recipe filter banner above the product grid.
   - Display `"Cocok N resep"` badge on Etalase `_ProductCard`s and `"Lihat Semua Resep Sehat"` in `_ProductDetailSheet`.
4. **Update & Add Tests + Full Verification**
   - Files: `test/market_provider_test.dart`, `test/mini_market_screen_test.dart`
   - Verify simulator popup, "Jangan tampilkan lagi" persistence, recipe-based catalog filtering, 1-tap add all recipe ingredients, all 55 catalog icons resolving, and zero overflow at `360dp` `1.3x` text scale.
