import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_icon_assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/food_assets.dart';
import '../../core/constants/typography.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/calm_widgets.dart';
import '../../data/local_food_catalog.dart';
import '../../data/local_market_catalog.dart';
import '../../data/models/market_model.dart';
import '../../data/models/nutrition_model.dart';
import '../../data/models/recipe_model.dart';
import '../../providers/app_providers.dart';
import '../menu/menu_catalog_screen.dart';
import '../menu/menu_detail_screen.dart';

String _formatRupiah(int amount) {
  final formatted = NumberFormat.decimalPattern('id_ID').format(amount);
  return 'Rp$formatted';
}

class MiniMarketScreen extends ConsumerStatefulWidget {
  final int initialTab;

  const MiniMarketScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<MiniMarketScreen> createState() => _MiniMarketScreenState();
}

class _MiniMarketScreenState extends ConsumerState<MiniMarketScreen> {
  final TextEditingController _searchController = TextEditingController();
  late int _activeTab; // 0: Etalase, 1: Dapur Saya
  bool _simulatorPopupChecked = false;
  ScaffoldMessengerState? _messenger;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab.clamp(0, 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeMarketAndRecipes();
    });
  }

  Future<void> _initializeMarketAndRecipes() async {
    if (!mounted) return;
    final market = ref.read(marketProvider);
    _searchController.text = market.searchQuery;
    if (!market.isLoaded) {
      await market.load();
    }
    if (!mounted) return;

    final edu = ref.read(educationProvider);
    if (!edu.isOnlineSynced && !edu.isLoading) {
      edu.fetchRecipes();
    }

    if (!_simulatorPopupChecked && !market.isSimulatorNoticeDismissed) {
      _simulatorPopupChecked = true;
      await _showSimulatorNoticeDialog(context, allowDontShowAgain: true);
    }
  }

  Future<void> _showSimulatorNoticeDialog(
    BuildContext context, {
    required bool allowDontShowAgain,
  }) async {
    final market = ref.read(marketProvider);
    var dontShowAgain = market.isSimulatorNoticeDismissed;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          title: Row(
            children: [
              const IconChip(
                icon: Icons.storefront_rounded,
                size: 42,
                circle: true,
                background: AppColors.primarySoft,
                foreground: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Info Simulator Belanja',
                      style: AppTypography.h2.copyWith(fontSize: 16),
                    ),
                    Text(
                      'Mini Market Si Cehat',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halaman Mini Market ini adalah fitur simulator untuk membantu Bunda merencanakan belanja bahan sehat keluarga.',
                  style: AppTypography.body.copyWith(height: 1.45),
                ),
                const SizedBox(height: AppSpacing.sm),
                const _SimulatorBullet(
                  icon: Icons.payments_outlined,
                  text:
                      'Bukan transaksi sungguhan — tidak ada pembayaran uang asli maupun pengiriman barang.',
                ),
                const SizedBox(height: 6),
                const _SimulatorBullet(
                  icon: Icons.calculate_outlined,
                  text:
                      'Harga produk bersifat perkiraan untuk simulasi anggaran belanja harian.',
                ),
                const SizedBox(height: 6),
                const _SimulatorBullet(
                  icon: Icons.restaurant_menu_rounded,
                  text:
                      'Katalog bahan terhubung dengan Resep Sehat & Dapur Saya untuk ide masak keluarga.',
                ),
                if (allowDontShowAgain) ...[
                  const SizedBox(height: AppSpacing.sm),
                  CheckboxListTile(
                    value: dontShowAgain,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    activeColor: AppColors.primary,
                    title: Text(
                      'Jangan tampilkan lagi',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onChanged: (val) =>
                        setDialogState(() => dontShowAgain = val ?? false),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: AppPillButton(
                label: 'Mengerti, Mulai Simulasi',
                onPressed: () async {
                  if (allowDontShowAgain && dontShowAgain) {
                    await market.setSimulatorNoticeDismissed(true);
                  }
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    _messenger?.hideCurrentSnackBar();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final market = ref.watch(marketProvider);
    final recipes = ref.watch(educationProvider.select((e) => e.allRecipes));
    final products = market.filteredProducts;
    final pantryLabel = market.pantryUniqueCount > 0
        ? 'Dapur (${market.pantryUniqueCount})'
        : 'Dapur Saya';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          AppHeader(
            compact: true,
            title: 'Mini Market',
            onBack: () {
              _messenger?.hideCurrentSnackBar();
              Navigator.of(context).pop();
            },
            actions: [
              HeaderIconButton(
                icon: Icons.info_outline_rounded,
                tooltip: 'Info Simulator',
                onPressed: () => _showSimulatorNoticeDialog(
                  context,
                  allowDontShowAgain: false,
                ),
              ),
              HeaderIconButton(
                icon: Icons.receipt_long_outlined,
                tooltip: 'Riwayat Belanja',
                badgeCount: market.history.length,
                badgeSemanticSuffix: 'transaksi',
                onPressed: () => _openHistorySheet(context),
              ),
              HeaderIconButton(
                icon: Icons.shopping_cart_outlined,
                tooltip: 'Keranjang Belanja',
                badgeCount: market.cartItemCount,
                badgeSemanticSuffix: 'item',
                onPressed: () => _openCartSheet(context),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.sm,
              AppSpacing.pageGutter,
              0,
            ),
            child: SegmentedPills(
              labels: ['Etalase', pantryLabel],
              selectedIndex: _activeTab,
              onSelected: (index) => setState(() => _activeTab = index),
            ),
          ),
          Expanded(
            child: _activeTab == 0
                ? _buildStoreTab(context, market, products, recipes)
                : _buildPantryTab(context, market, recipes),
          ),
        ],
      ),
      bottomNavigationBar: market.cartItemCount > 0
          ? _buildCartSummaryBar(context, market)
          : null,
    );
  }

  Widget _buildStoreTab(
    BuildContext context,
    MarketProvider market,
    List<MarketProduct> products,
    List<RecipeModel> recipes,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.md,
        AppSpacing.pageGutter,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSimulationBanner(),
          const SizedBox(height: AppSpacing.sm),
          _buildBudgetCard(context, market),
          const SizedBox(height: AppSpacing.md),
          if (recipes.isNotEmpty) ...[
            _buildRecipeBridgeSection(context, market, recipes),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildBundleSection(context, market),
          const SizedBox(height: AppSpacing.md),
          _buildSearchBar(market),
          const SizedBox(height: AppSpacing.sm),
          _buildCategoryChips(market),
          if (market.selectedRecipeFilter != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildActiveRecipeFilterBanner(
              context,
              market,
              market.selectedRecipeFilter!,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  market.selectedRecipeFilter != null
                      ? 'Bahan untuk ${market.selectedRecipeFilter!.name}'
                      : 'Etalase Bahan Sehat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.h2.copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('${products.length} produk', style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (products.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Produk tidak ditemukan',
                message: 'Coba kata kunci lain atau reset filter bahan.',
                actionLabel: 'Reset Filter',
                onAction: () {
                  _searchController.clear();
                  market.setSearchQuery('');
                  market.setCategory('Semua');
                  market.clearRecipeFilter();
                },
              ),
            )
          else
            _buildProductGrid(context, products, market, recipes),
        ],
      ),
    );
  }

  Widget _buildPantryTab(
    BuildContext context,
    MarketProvider market,
    List<RecipeModel> recipes,
  ) {
    final pantryEntries = market.pantryEntries;
    final recipeMatches = market.matchRecipes(recipes);
    final readyCount = recipeMatches.where((m) => m.isReady).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.md,
        AppSpacing.pageGutter,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MintSection(
            padding: const EdgeInsets.all(AppSpacing.md),
            radius: AppRadius.xl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconChip(
                      icon: Icons.kitchen_outlined,
                      size: 40,
                      background: AppColors.surface,
                      foreground: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dapur Pintar Keluarga',
                            style: AppTypography.h2.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            pantryEntries.isEmpty
                                ? 'Hasil belanja dari Mini Market otomatis masuk ke sini.'
                                : '${market.pantryUniqueCount} jenis bahan tersedia • $readyCount resep siap masak',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (pantryEntries.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppPillButton(
                          label: 'Tambah Bahan',
                          icon: Icons.add_shopping_cart_rounded,
                          height: 38,
                          variant: AppPillVariant.primary,
                          onPressed: () => setState(() => _activeTab = 0),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      AppPillButton(
                        label: 'Kosongkan',
                        height: 38,
                        expanded: false,
                        variant: AppPillVariant.soft,
                        onPressed: () => _confirmClearPantry(context, market),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Stok Bahan di Dapur',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.h2.copyWith(fontSize: 16),
                ),
              ),
              Text(
                '${market.pantryItemCount} unit',
                style: AppTypography.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (pantryEntries.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: EmptyState(
                icon: Icons.kitchen_outlined,
                title: 'Stok dapur masih kosong',
                message:
                    'Pilih bahan di Etalase lalu simpan belanja agar otomatis tercatat di Dapur Saya.',
                actionLabel: 'Belanja di Etalase',
                onAction: () => setState(() => _activeTab = 0),
              ),
            )
          else
            Column(
              children: [
                for (final entry in pantryEntries) ...[
                  _PantryItemCard(
                    entry: entry,
                    onIncrement: () => market.addToPantry(entry.product.id),
                    onDecrement: () =>
                        market.decrementFromPantry(entry.product.id),
                    onRemove: () => market.removeFromPantry(entry.product.id),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ide Olahan dari Dapur',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.h2.copyWith(fontSize: 16),
                ),
              ),
              Text(
                '${recipeMatches.length} resep',
                style: AppTypography.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (pantryEntries.isEmpty)
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Rekomendasi resep sehat akan muncul otomatis setelah ada bahan di Dapur Saya.',
                style: AppTypography.caption,
              ),
            )
          else if (recipeMatches.isEmpty)
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Belum ada resep lokal yang cocok dengan kombinasi bahan saat ini. Coba tambah bahan protein atau sayur lain dari Etalase.',
                style: AppTypography.caption,
              ),
            )
          else
            Column(
              children: [
                for (final match in recipeMatches) ...[
                  _RecipeMatchCard(
                    match: match,
                    onOpenRecipe: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MenuDetailScreen(recipe: match.recipe),
                      ),
                    ),
                    onAddMissing: match.missingProductIds.isEmpty
                        ? null
                        : () async {
                            for (final id in match.missingProductIds) {
                              await market.addToCart(id);
                            }
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${match.missingProductIds.length} bahan kurang ditambahkan ke keranjang.',
                                ),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSimulationBanner() {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => _showSimulatorNoticeDialog(
          context,
          allowDontShowAgain: false,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs + 2,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Mode Simulator Belanja — bukan transaksi uang asli. Ketuk untuk info lengkap.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.text,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeBridgeSection(
    BuildContext context,
    MarketProvider market,
    List<RecipeModel> recipes,
  ) {
    final activeRecipeId = market.selectedRecipeFilter?.id;
    final linkedRecipes = recipes
        .where((r) => market.productIdsForRecipe(r).isNotEmpty)
        .take(8)
        .toList();
    if (linkedRecipes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Belanja dari Resep Sehat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.h2.copyWith(fontSize: 16),
                  ),
                  Text(
                    'Filter etalase atau masukkan semua bahan resep sekaligus',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MenuCatalogScreen()),
              ),
              child: const Text('Lihat Resep'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final recipe in linkedRecipes) ...[
                _RecipeCatalogCard(
                  recipe: recipe,
                  matchedCount: market.productIdsForRecipe(recipe).length,
                  selected: activeRecipeId == recipe.id,
                  onOpenRecipe: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MenuDetailScreen(recipe: recipe),
                    ),
                  ),
                  onToggleFilter: () => market.filterByRecipe(recipe),
                  onAddAllIngredients: () async {
                    final res = await market.addRecipeIngredientsToCart(
                      recipe.ingredients,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            res.addedCount > 0
                                ? '${res.addedCount} bahan "${recipe.name}" ditambahkan ke keranjang.'
                                : 'Bahan resep belum tersedia di etalase.',
                          ),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveRecipeFilterBanner(
    BuildContext context,
    MarketProvider market,
    RecipeModel recipe,
  ) {
    return MintSection(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      radius: AppRadius.lg,
      child: Row(
        children: [
          const Icon(
            Icons.restaurant_menu_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Filter Resep: ${recipe.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MenuDetailScreen(recipe: recipe),
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
            ),
            child: const Text('Resep'),
          ),
          TextButton(
            onPressed: market.clearRecipeFilter,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
              foregroundColor: AppColors.dangerText,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, MarketProvider market) {
    final isOver = market.isOverBudget;
    final nearLimit = !isOver && market.budgetProgress >= 0.85;
    final barColor = isOver
        ? AppColors.dangerText
        : (nearLimit ? AppColors.warning : AppColors.primary);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      borderColor: isOver ? AppColors.riskHighBorder : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconChip(
                icon: isOver
                    ? Icons.warning_amber_rounded
                    : Icons.account_balance_wallet_outlined,
                assetPath: isOver ? null : AppIconAssets.wallet,
                size: 40,
                background: isOver
                    ? AppColors.riskHighBg
                    : AppColors.primarySoft,
                foreground: isOver ? AppColors.dangerText : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Anggaran Aktif', style: AppTypography.caption),
                    Text(
                      _formatRupiah(market.budgetLimit),
                      style: AppTypography.h2.copyWith(fontSize: 18),
                    ),
                  ],
                ),
              ),
              AppPillButton(
                label: 'Ubah',
                icon: Icons.edit_outlined,
                height: 36,
                expanded: false,
                variant: AppPillVariant.soft,
                onPressed: () => _openBudgetSheet(context, market),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadius.button,
            child: LinearProgressIndicator(
              value: market.budgetProgress,
              minHeight: 8,
              backgroundColor: AppColors.primarySoft,
              color: barColor,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Keranjang', style: AppTypography.caption),
                    const SizedBox(height: 2),
                    Text(
                      _formatRupiah(market.cartTotal),
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isOver ? AppColors.dangerText : AppColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      isOver ? 'Melebihi Anggaran' : 'Sisa Anggaran',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isOver
                          ? '+${_formatRupiah(market.overBudgetAmount)}'
                          : _formatRupiah(market.budgetRemaining),
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isOver
                            ? AppColors.dangerText
                            : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBundleSection(BuildContext context, MarketProvider market) {
    final bundles = market.bundlePresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paket Belanja Cepat',
          style: AppTypography.h2.copyWith(fontSize: 15),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final bundle in bundles) ...[
                SizedBox(
                  width: 224,
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            for (final id in bundle.productIds.take(4))
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: FoodAssetImage(
                                    foodIdOrName: id,
                                    size: 22,
                                  ),
                                ),
                              ),
                            if (bundle.productIds.length > 4)
                              Text(
                                '+${bundle.productIds.length - 4}',
                                style: AppTypography.micro.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          bundle.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          bundle.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _formatRupiah(market.bundlePrice(bundle)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            AppPillButton(
                              label: 'Isi',
                              icon: Icons.add_rounded,
                              height: 32,
                              expanded: false,
                              variant: AppPillVariant.soft,
                              onPressed: () async {
                                final added = await market.applyBundle(bundle);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '$added bahan dari ${bundle.title} masuk keranjang.',
                                    ),
                                    backgroundColor: AppColors.primary,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(MarketProvider market) {
    return TextField(
      controller: _searchController,
      onChanged: market.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Cari bahan (wortel, ikan, tempe...)',
        hintStyle: AppTypography.caption.copyWith(
          color: AppColors.textPlaceholder,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        suffixIcon: market.searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  _searchController.clear();
                  market.setSearchQuery('');
                },
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(MarketProvider market) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final cat in marketCategories) ...[
            _CategoryChip(
              label: cat,
              selected: market.selectedCategory == cat,
              onTap: () => market.setCategory(cat),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }

  Widget _buildProductGrid(
    BuildContext context,
    List<MarketProduct> products,
    MarketProvider market,
    List<RecipeModel> recipes,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final tileWidth =
            (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final product in products) ...[
              Builder(
                builder: (context) {
                  final related = market.recipesUsingProduct(
                    product.id,
                    recipes,
                  );
                  return SizedBox(
                    width: tileWidth,
                    child: _ProductCard(
                      product: product,
                      quantity: market.quantityOf(product.id),
                      pantryQuantity: market.pantryQuantityOf(product.id),
                      recipeCount: related.length,
                      onTap: () => _openProductDetailSheet(
                        context,
                        product,
                        related,
                      ),
                      onAdd: () => market.addToCart(product.id),
                      onDecrement: () => market.decrementFromCart(product.id),
                    ),
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCartSummaryBar(BuildContext context, MarketProvider market) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.float,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${market.cartItemCount} item di keranjang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                    Text(
                      _formatRupiah(market.cartTotal),
                      style: AppTypography.h2.copyWith(
                        fontSize: 17,
                        color: market.isOverBudget
                            ? AppColors.dangerText
                            : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppPillButton(
                label: 'Keranjang',
                icon: Icons.shopping_cart_checkout_rounded,
                height: 44,
                expanded: false,
                onPressed: () => _openCartSheet(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClearPantry(
    BuildContext context,
    MarketProvider market,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kosongkan Dapur Saya?'),
        content: const Text(
          'Semua stok bahan di Dapur Saya akan dihapus. Riwayat belanja tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Kosongkan',
              style: TextStyle(color: AppColors.dangerText),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await market.clearPantry();
    }
  }

  void _openProductDetailSheet(
    BuildContext context,
    MarketProduct product,
    List<RecipeModel> relatedRecipes,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      builder: (_) => _ProductDetailSheet(
        product: product,
        relatedRecipes: relatedRecipes,
        onOpenRecipe: (recipe) {
          Navigator.of(context).pop();
          Navigator.of(this.context).push(
            MaterialPageRoute(builder: (_) => MenuDetailScreen(recipe: recipe)),
          );
        },
      ),
    );
  }

  void _openBudgetSheet(BuildContext context, MarketProvider market) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      builder: (_) => _BudgetEditorSheet(
        initialBudget: market.budgetLimit,
        onSave: (limit) => market.setBudget(limit),
      ),
    );
  }

  void _openCartSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      builder: (_) => _CartSheet(
        onCheckoutMessage: (message, ok) {
          if (!mounted) return;
          ScaffoldMessenger.of(this.context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: ok ? AppColors.primary : AppColors.dangerText,
              action: ok
                  ? SnackBarAction(
                      label: 'Lihat Dapur',
                      textColor: AppColors.onPrimary,
                      onPressed: () {
                        if (mounted) setState(() => _activeTab = 1);
                      },
                    )
                  : null,
            ),
          );
        },
        onCartCleared: (snapshot) {
          if (!mounted) return;
          ScaffoldMessenger.of(this.context).showSnackBar(
            SnackBar(
              content: const Text('Keranjang dikosongkan.'),
              action: SnackBarAction(
                label: 'Urungkan',
                onPressed: () =>
                    ref.read(marketProvider).restoreCartSnapshot(snapshot),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openHistorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      builder: (_) => _HistorySheet(
        onReordered: (added) {
          if (!mounted) return;
          ScaffoldMessenger.of(this.context).showSnackBar(
            SnackBar(
              content: Text('$added item dimasukkan kembali ke keranjang.'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: AppRadius.button,
        child: InkWell(
          borderRadius: AppRadius.button,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 2,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.button,
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.text,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final MarketProduct product;
  final int quantity;
  final int pantryQuantity;
  final int recipeCount;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onDecrement;

  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.pantryQuantity,
    this.recipeCount = 0,
    required this.onTap,
    required this.onAdd,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      borderColor: quantity > 0 ? AppColors.primary : AppColors.border,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 92,
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Center(
                  child: FoodAssetImage(foodIdOrName: product.id, size: 72),
                ),
              ),
              if (pantryQuantity > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.94),
                      borderRadius: AppRadius.button,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Dapur: $pantryQuantity',
                      style: AppTypography.micro.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            product.shelfSpot,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.micro.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Per ${product.unit}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption,
          ),
          const SizedBox(height: 4),
          Text(
            product.nutritionHint,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.micro.copyWith(
              color: AppColors.textMuted,
              height: 1.3,
            ),
          ),
          if (recipeCount > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.chipPeachBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.restaurant_menu_rounded,
                    size: 11,
                    color: AppColors.chipPeachFg,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Cocok $recipeCount resep',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.micro.copyWith(
                        color: AppColors.chipPeachFg,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            _formatRupiah(product.price),
            style: AppTypography.title.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (quantity == 0)
            SizedBox(
              width: double.infinity,
              child: AppPillButton(
                label: 'Tambah',
                icon: Icons.add_rounded,
                height: 40,
                variant: AppPillVariant.soft,
                onPressed: onAdd,
              ),
            )
          else
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: AppRadius.button,
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  _StepperButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Kurangi ${product.name}',
                    onTap: onDecrement,
                  ),
                  Expanded(
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  _StepperButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Tambah ${product.name}',
                    onTap: onAdd,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PantryItemCard extends StatelessWidget {
  final MarketPantryEntry entry;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _PantryItemCard({
    required this.entry,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: FoodAssetImage(foodIdOrName: entry.product.id, size: 40),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${entry.product.shelfSpot} • ${entry.product.unit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepperButton(
                icon: Icons.remove_circle_outline_rounded,
                tooltip: 'Kurangi stok ${entry.product.name}',
                onTap: onDecrement,
              ),
              Text(
                '${entry.quantity}',
                style: AppTypography.title.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              _StepperButton(
                icon: Icons.add_circle_outline_rounded,
                tooltip: 'Tambah stok ${entry.product.name}',
                onTap: onIncrement,
              ),
              _StepperButton(
                icon: Icons.delete_outline_rounded,
                tooltip: 'Hapus ${entry.product.name} dari dapur',
                color: AppColors.dangerText,
                onTap: onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecipeMatchCard extends StatelessWidget {
  final MarketRecipeMatch match;
  final VoidCallback onOpenRecipe;
  final VoidCallback? onAddMissing;

  const _RecipeMatchCard({
    required this.match,
    required this.onOpenRecipe,
    this.onAddMissing,
  });

  @override
  Widget build(BuildContext context) {
    final missingNames = match.missingProductIds
        .map((id) => localMarketCatalogById[id]?.name ?? id)
        .join(', ');

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onOpenRecipe,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: FoodAssetImage(
                  foodIdOrName: match.recipe.name,
                  size: 38,
                  fallbackEmoji: match.recipe.iconEmoji,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      match.recipe.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      match.recipe.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              StatusBadge(
                label: match.isReady
                    ? 'Siap Masak'
                    : '${match.matchedProductIds.length}/${match.totalRecognizedIngredients} bahan',
                dense: true,
                background: match.isReady
                    ? AppColors.primarySoft
                    : AppColors.chipPeachBg,
                foreground: match.isReady
                    ? AppColors.primary
                    : AppColors.chipPeachFg,
                borderColor: null,
              ),
            ],
          ),
          if (match.missingProductIds.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Kurang: $missingNames',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.micro.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                if (onAddMissing != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  AppPillButton(
                    label: '+ Bahan',
                    height: 30,
                    expanded: false,
                    variant: AppPillVariant.soft,
                    onPressed: onAddMissing,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductDetailSheet extends ConsumerWidget {
  final MarketProduct product;
  final List<RecipeModel> relatedRecipes;
  final void Function(RecipeModel recipe) onOpenRecipe;

  const _ProductDetailSheet({
    required this.product,
    required this.relatedRecipes,
    required this.onOpenRecipe,
  });

  FoodItem? _findNutritionMatch(List<FoodItem> dynamicFoods) {
    final sources = dynamicFoods.isNotEmpty ? dynamicFoods : localFoodCatalog;
    for (final food in sources) {
      if (FoodAssets.resolveId(food.name) == product.id) {
        return food;
      }
    }
    if (dynamicFoods.isNotEmpty) {
      for (final food in localFoodCatalog) {
        if (FoodAssets.resolveId(food.name) == product.id) {
          return food;
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final market = ref.watch(marketProvider);
    final dynamicFoods = ref.watch(nutritionProvider.select((n) => n.foods));
    final qty = market.quantityOf(product.id);
    final pantryQty = market.pantryQuantityOf(product.id);
    final nutritionMatch = _findNutritionMatch(dynamicFoods);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: FoodAssetImage(foodIdOrName: product.id, size: 68),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusBadge(
                            label: product.shelfSpot,
                            dense: true,
                            background: AppColors.primarySoft,
                            foreground: AppColors.primary,
                            borderColor: null,
                          ),
                          if (pantryQty > 0)
                            StatusBadge(
                              label: 'Di dapur: $pantryQty',
                              dense: true,
                              background: AppColors.chipTealBg,
                              foreground: AppColors.chipTealFg,
                              borderColor: null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(product.name, style: AppTypography.h2),
                      Text(
                        '${_formatRupiah(product.price)} / ${product.unit}',
                        style: AppTypography.title.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            MintSection(
              padding: const EdgeInsets.all(AppSpacing.sm),
              radius: AppRadius.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manfaat & Tips Simpan',
                    style: AppTypography.title.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(product.nutritionHint, style: AppTypography.body),
                  const SizedBox(height: 4),
                  Text(
                    product.storageTip,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (nutritionMatch != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perkiraan Gizi per 100 g (${nutritionMatch.name})',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _MiniNutrientBadge(
                          label:
                              '${nutritionMatch.per100g.caloriesKkal} kkal',
                        ),
                        _MiniNutrientBadge(
                          label:
                              'Protein ${nutritionMatch.per100g.proteinGram}g',
                        ),
                        _MiniNutrientBadge(
                          label: 'Serat ${nutritionMatch.per100g.fiberGram}g',
                        ),
                        _MiniNutrientBadge(
                          label: 'Gula ${nutritionMatch.per100g.sugarGram}g',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (relatedRecipes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Cocok untuk Resep Sehat (${relatedRecipes.length})',
                      style: AppTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MenuCatalogScreen(),
                        ),
                      );
                    },
                    child: const Text('Semua Resep'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final recipe in relatedRecipes.take(5)) ...[
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  onTap: () => onOpenRecipe(recipe),
                  child: Row(
                    children: [
                      FoodAssetImage(
                        foodIdOrName: recipe.name,
                        size: 32,
                        fallbackEmoji: recipe.iconEmoji,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          recipe.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.chevron,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                AppPillButton(
                  label: '+ Dapur',
                  icon: Icons.kitchen_outlined,
                  expanded: false,
                  variant: AppPillVariant.soft,
                  onPressed: () {
                    market.addToPantry(product.id);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: qty == 0
                      ? AppPillButton(
                          label: 'Tambah ke Keranjang',
                          icon: Icons.add_shopping_cart_rounded,
                          onPressed: () => market.addToCart(product.id),
                        )
                      : Container(
                          height: AppSizes.buttonHeight,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.button,
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Row(
                            children: [
                              _StepperButton(
                                icon: Icons.remove_rounded,
                                tooltip: 'Kurangi ${product.name}',
                                onTap: () =>
                                    market.decrementFromCart(product.id),
                              ),
                              Expanded(
                                child: Text(
                                  '$qty di keranjang',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.title.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              _StepperButton(
                                icon: Icons.add_rounded,
                                tooltip: 'Tambah ${product.name}',
                                onTap: () => market.addToCart(product.id),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniNutrientBadge extends StatelessWidget {
  final String label;

  const _MiniNutrientBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: AppRadius.button,
      ),
      child: Text(
        label,
        style: AppTypography.micro.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadius.button,
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

class _BudgetEditorSheet extends StatefulWidget {
  final int initialBudget;
  final Future<void> Function(int limit) onSave;

  const _BudgetEditorSheet({required this.initialBudget, required this.onSave});

  @override
  State<_BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends State<_BudgetEditorSheet> {
  late final TextEditingController _controller;
  String? _errorText;

  static const List<int> _presets = [75000, 100000, 150000, 250000];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialBudget}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cleaned = _controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(cleaned);
    if (parsed == null || parsed < MarketProvider.minBudget) {
      setState(() {
        _errorText =
            'Masukkan nominal minimal ${_formatRupiah(MarketProvider.minBudget)}.';
      });
      return;
    }
    await widget.onSave(parsed);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Atur Anggaran Belanja', style: AppTypography.h2),
          const SizedBox(height: 4),
          Text(
            'Pilih nominal cepat atau ketik anggaran belanja keluarga.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final preset in _presets)
                AppPillButton(
                  label: _formatRupiah(preset),
                  height: 36,
                  expanded: false,
                  variant: AppPillVariant.soft,
                  onPressed: () {
                    _controller.text = '$preset';
                    setState(() => _errorText = null);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            onChanged: (_) {
              if (_errorText != null) setState(() => _errorText = null);
            },
            decoration: InputDecoration(
              labelText: 'Batas anggaran (Rp)',
              prefixText: 'Rp ',
              errorText: _errorText,
              filled: true,
              fillColor: AppColors.bg,
              border: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppPillButton(label: 'Simpan Anggaran', onPressed: _submit),
        ],
      ),
    );
  }
}

class _CartSheet extends ConsumerWidget {
  final void Function(String message, bool ok) onCheckoutMessage;
  final void Function(Map<String, int> snapshot) onCartCleared;

  const _CartSheet({
    required this.onCheckoutMessage,
    required this.onCartCleared,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final market = ref.watch(marketProvider);
    final entries = market.cartEntries;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Keranjang Belanja',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  StatusBadge(
                    label: '${market.cartItemCount} item',
                    background: AppColors.primarySoft,
                    foreground: AppColors.primary,
                    borderColor: null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: EmptyState(
                    icon: Icons.shopping_basket_outlined,
                    title: 'Keranjang masih kosong',
                    message: 'Pilih bahan dari etalase Mini Market.',
                  ),
                )
              else ...[
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return AppCard(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: FoodAssetImage(
                                foodIdOrName: entry.product.id,
                                size: 40,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.title.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${_formatRupiah(entry.product.price)} × ${entry.quantity}',
                                    style: AppTypography.caption,
                                  ),
                                  Text(
                                    _formatRupiah(entry.subtotal),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _StepperButton(
                                  icon: Icons.remove_circle_outline_rounded,
                                  tooltip: 'Kurangi ${entry.product.name}',
                                  onTap: () => market.decrementFromCart(
                                    entry.product.id,
                                  ),
                                ),
                                Text(
                                  '${entry.quantity}',
                                  style: AppTypography.title.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                _StepperButton(
                                  icon: Icons.add_circle_outline_rounded,
                                  tooltip: 'Tambah ${entry.product.name}',
                                  onTap: () =>
                                      market.addToCart(entry.product.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (market.isOverBudget) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.riskHighBg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.riskHighBorder),
                    ),
                    child: Text(
                      'Total melebihi anggaran sebesar ${_formatRupiah(market.overBudgetAmount)}. Kurangi item atau naikkan anggaran.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.riskHighFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total Perkiraan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _formatRupiah(market.cartTotal),
                      style: AppTypography.h2.copyWith(
                        color: market.isOverBudget
                            ? AppColors.dangerText
                            : AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    AppPillButton(
                      label: 'Kosongkan',
                      variant: AppPillVariant.soft,
                      expanded: false,
                      onPressed: () async {
                        final snapshot = Map<String, int>.from(market.cart);
                        await market.clearCart();
                        if (context.mounted) Navigator.of(context).pop();
                        onCartCleared(snapshot);
                      },
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: AppPillButton(
                        label: 'Simpan ke Dapur',
                        onPressed: market.isOverBudget
                            ? null
                            : () async {
                                final result = await market.checkout();
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                                onCheckoutMessage(result.message, result.ok);
                              },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HistorySheet extends ConsumerWidget {
  final void Function(int addedCount) onReordered;

  const _HistorySheet({required this.onReordered});

  String _formatOrderDate(DateTime dt) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
    } catch (_) {
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final market = ref.watch(marketProvider);
    final history = market.history;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Riwayat Simulasi Belanja',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2,
                    ),
                  ),
                  if (history.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.xs),
                    AppPillButton(
                      label: 'Bersihkan',
                      height: 32,
                      expanded: false,
                      variant: AppPillVariant.soft,
                      onPressed: () => market.clearHistory(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (history.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada riwayat belanja',
                    message:
                        'Simpan keranjang belanja Anda untuk melihat catatan simulasi di sini.',
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: history.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final order = history[index];
                      final summary = order.items
                          .map((i) => '${i.name} ×${i.quantity}')
                          .join(', ');

                      return AppCard(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatOrderDate(order.createdAt),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  _formatRupiah(order.totalPrice),
                                  style: AppTypography.title.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              summary,
                              style: AppTypography.caption,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerRight,
                              child: AppPillButton(
                                label: 'Belanja Lagi',
                                icon: Icons.replay_rounded,
                                height: 32,
                                expanded: false,
                                variant: AppPillVariant.soft,
                                onPressed: () async {
                                  final added = await market.reorderOrder(
                                    order,
                                  );
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                  }
                                  if (added > 0) onReordered(added);
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimulatorBullet extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SimulatorBullet({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: AppTypography.caption.copyWith(
              color: AppColors.text,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _RecipeCatalogCard extends StatelessWidget {
  final RecipeModel recipe;
  final int matchedCount;
  final bool selected;
  final VoidCallback onOpenRecipe;
  final VoidCallback onToggleFilter;
  final VoidCallback onAddAllIngredients;

  const _RecipeCatalogCard({
    required this.recipe,
    required this.matchedCount,
    required this.selected,
    required this.onOpenRecipe,
    required this.onToggleFilter,
    required this.onAddAllIngredients,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = recipe.resolvedImageUrl?.trim();
    return SizedBox(
      width: 236,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        borderColor: selected ? AppColors.primary : AppColors.border,
        color: selected ? AppColors.primarySoft : AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: onOpenRecipe,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      width: 48,
                      height: 48,
                      color: selected ? AppColors.surface : AppColors.primarySoft,
                      alignment: Alignment.center,
                      child: (imageUrl != null && imageUrl.isNotEmpty)
                          ? Image.network(
                              imageUrl,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => FoodAssetImage(
                                foodIdOrName: recipe.name,
                                size: 36,
                                fallbackEmoji: recipe.iconEmoji,
                              ),
                            )
                          : FoodAssetImage(
                              foodIdOrName: recipe.name,
                              size: 36,
                              fallbackEmoji: recipe.iconEmoji,
                            ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$matchedCount bahan di etalase',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onToggleFilter,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor: selected
                          ? AppColors.primary
                          : AppColors.surface,
                      foregroundColor: selected
                          ? AppColors.onPrimary
                          : AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: Text(
                      selected ? 'Aktif ✓' : 'Filter Bahan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: FilledButton(
                    onPressed: onAddAllIngredients,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text(
                      '+ Bahan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
