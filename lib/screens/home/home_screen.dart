import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_translations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/shopping_habits_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_detail_sheet.dart';
import '../cart/cart_screen.dart';
import '../location/location_picker_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategoryKey = 'all';
  String _selectedStore = kAllStoresKey;
  String _searchQuery = '';
  bool _showFavoritesOnly = false;
  bool _isChecklistExpanded = true;

  static const List<({String key, IconData icon})> _aisles = [
    (key: 'all', icon: Icons.apps_rounded),
    (key: 'vegetables', icon: Icons.eco_rounded),
    (key: 'grains', icon: Icons.rice_bowl_rounded),
    (key: 'spices', icon: Icons.water_drop_rounded),
    (key: 'tubers', icon: Icons.spa_rounded),
    (key: 'fresh', icon: Icons.egg_alt_rounded),
  ];

  static const List<({String labelKey, String canonicalTerm, IconData icon})>
      _quickSuggestions = [
    (
      labelKey: 'sug_tomatoes',
      canonicalTerm: 'tomato',
      icon: Icons.local_florist_rounded,
    ),
    (
      labelKey: 'sug_rice',
      canonicalTerm: 'rice',
      icon: Icons.rice_bowl_rounded,
    ),
    (
      labelKey: 'sug_zomi',
      canonicalTerm: 'zomi',
      icon: Icons.water_drop_rounded,
    ),
    (
      labelKey: 'sug_yam',
      canonicalTerm: 'yam',
      icon: Icons.spa_rounded,
    ),
    (
      labelKey: 'sug_eggs',
      canonicalTerm: 'egg',
      icon: Icons.egg_alt_rounded,
    ),
  ];

  static const Map<String, String> _langFlags = {
    'FR': '🇫🇷 FR',
    'EN': '🇬🇧 EN',
    'ZH': '🇨🇳 ZH',
    'JA': '🇯🇵 JA',
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  void _openLocationPicker() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DeliveryAddressScreen()),
    );
  }

  String _normalizeText(String input) {
    return input
        .toLowerCase()
        .replaceAll('œ', 'oe')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('î', 'i')
        .trim();
  }

  bool _matchesSearch(Product product, String rawQuery, String lang) {
    final q = _normalizeText(rawQuery);
    if (q.isEmpty) return true;

    // Correspondance directe dans les noms multilingues, le rayon ou le magasin.
    final allNames = product.names.values.map(_normalizeText).join(' ');
    final store = _normalizeText(product.store);
    if (allNames.contains(q) || store.contains(q)) {
      return true;
    }

    // Tolérance pour les suggestions multilingues (ex: "お米" -> riz, "oeufs" -> œufs).
    if ((q == 'riz' || q == 'rice' || q == '大米' || q == 'お米') &&
        product.categoryKey == 'grains' &&
        product.id == '3') {
      return true;
    }
    if ((q.contains('zomi') || q.contains('棕榈') || q.contains('ゾミ')) &&
        product.id == '4') {
      return true;
    }
    if ((q.contains('igname') ||
            q.contains('yam') ||
            q.contains('山药') ||
            q.contains('ヤム')) &&
        product.id == '7') {
      return true;
    }
    if ((q.contains('oeuf') ||
            q.contains('egg') ||
            q.contains('鸡蛋') ||
            q.contains('卵')) &&
        product.id == '8') {
      return true;
    }
    if ((q.contains('tomat') || q.contains('番茄') || q.contains('トマト')) &&
        product.id == '1') {
      return true;
    }

    return _normalizeText(product.getName(lang)).contains(q);
  }

  String _greetingText(String lang) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return AppTranslations.t(lang, 'greeting_morning');
    } else if (hour >= 12 && hour < 18) {
      return AppTranslations.t(lang, 'greeting_afternoon');
    } else {
      return AppTranslations.t(lang, 'greeting_evening');
    }
  }

  void _applyQuickSuggestion(String label) {
    if (_searchQuery.trim().toLowerCase() == label.toLowerCase()) {
      _searchController.clear();
      setState(() => _searchQuery = '');
    } else {
      _searchController.text = label;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: label.length),
      );
      setState(() {
        _selectedCategoryKey = 'all';
        _showFavoritesOnly = false;
        _searchQuery = label;
      });
    }
  }

  void _showOrderHistorySheet(String lang) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Consumer(
          builder: (context, ref, _) {
            final orders = ref.watch(
              shoppingHabitsProvider.select((s) => s.orderHistory),
            );
            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.4,
              maxChildSize: 0.88,
              expand: false,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppTranslations.t(lang, 'my_orders'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.marineBlue,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: orders.isEmpty
                            ? Center(
                                child: Text(
                                  AppTranslations.t(lang, 'no_orders_yet'),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: orders.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) {
                                  final order = orders[index];
                                  return Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              order.id,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                                color: AppColors.marineBlue,
                                              ),
                                            ),
                                            Text(
                                              'GHS ${order.total.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                                color: AppColors.islandGreen,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          order.deliveryAddress,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          order.items
                                              .map((i) =>
                                                  '${i.quantity}× ${i.productName}')
                                              .join(', '),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.marineBlue,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          height: 48,
                                          child: ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.islandGreen,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            onPressed: () {
                                              final cartNotifier = ref
                                                  .read(cartProvider.notifier);
                                              for (final line in order.items) {
                                                final product = dummyProducts
                                                    .where((p) =>
                                                        p.id == line.productId)
                                                    .firstOrNull;
                                                if (product != null) {
                                                  cartNotifier
                                                      .addItemWithQuantity(
                                                    product,
                                                    line.quantity,
                                                  );
                                                }
                                              }
                                              Navigator.pop(sheetCtx);
                                              _openCart();
                                            },
                                            icon: const Icon(
                                                Icons.replay_rounded,
                                                size: 18),
                                            label: Text(
                                              AppTranslations.t(
                                                  lang, 'reorder_last'),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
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
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final favorites = ref.watch(favoritesProvider);
    final lang = ref.watch(languageProvider);
    final location = ref.watch(locationProvider);
    final isLoggedIn = ref.watch(authProvider);
    final habits = ref.watch(shoppingHabitsProvider);

    final totalItems = cart.values.fold<int>(0, (s, item) => s + item.quantity);
    final totalPrice = cart.values.fold<double>(
      0.0,
      (s, item) => s + (item.product.price * item.quantity),
    );

    final habitProducts = habits.resolveHabitProducts(
      catalog: dummyProducts,
      favoriteIds: favorites,
      limit: 6,
    );

    final missingChecklistProducts =
        habits.missingChecklistProducts(dummyProducts);

    final filteredProducts = dummyProducts.where((product) {
      final matchesCategory = _selectedCategoryKey == 'all' ||
          product.categoryKey == _selectedCategoryKey;
      final matchesStore =
          _selectedStore == kAllStoresKey || product.store == _selectedStore;
      final matchesFav =
          !_showFavoritesOnly || favorites.contains(product.id);
      final matchesSearch = _matchesSearch(product, _searchQuery, lang);
      return matchesCategory && matchesStore && matchesFav && matchesSearch;
    }).toList();

    final hasActiveFilters = _selectedCategoryKey != 'all' ||
        _selectedStore != kAllStoresKey ||
        _searchQuery.isNotEmpty ||
        _showFavoritesOnly;

    final itemLabel = totalItems <= 1
        ? AppTranslations.t(lang, 'items_singular')
        : AppTranslations.t(lang, 'items_plural');

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.surface,
      drawer: _buildDrawer(
        lang: lang,
        locationLabel: location.label,
        favoritesCount: favorites.length,
        ordersCount: habits.orderHistory.length,
        isLoggedIn: isLoggedIn,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // 1. En-tête épuré (Menu + Livrer à en 1 clic + Langue)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => _scaffoldKey.currentState?.openDrawer(),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.menu_rounded,
                              color: AppColors.marineBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: _openLocationPicker,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: AppColors.islandGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          AppTranslations.t(lang, 'deliver_to'),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          location.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                            color: AppColors.marineBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20,
                                    color: AppColors.marineBlue,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _buildLanguageMenu(lang),
                      ],
                    ),
                  ),
                ),

                // 2. Salutation chaleureuse & contextuelle + Barre de recherche large
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greetingText(lang),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.marineBlue,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppTranslations.t(lang, 'greeting_subtitle'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.marineBlue,
                          ),
                          decoration: InputDecoration(
                            hintText: AppTranslations.t(lang, 'search_hint'),
                            hintStyle: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.search_rounded,
                                color: AppColors.marineBlue,
                                size: 24,
                              ),
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Suggestions visuelles rapides
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickSuggestions.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final sug = _quickSuggestions[index];
                        final label = AppTranslations.t(lang, sug.labelKey);
                        final isSelected = _searchQuery.trim().toLowerCase() ==
                            label.toLowerCase();

                        return InkWell(
                          onTap: () => _applyQuickSuggestion(label),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.islandGreen
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  sug.icon,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.islandGreen,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.marineBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // 3. Section auto-évolutive : "Vos essentiels habituels"
                if (!hasActiveFilters) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppTranslations.t(lang, 'habits_title'),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.marineBlue,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppTranslations.t(
                              lang,
                              habits.hasPersonalHistory || favorites.isNotEmpty
                                  ? 'habits_subtitle_personal'
                                  : 'habits_subtitle_starter',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 168,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: habitProducts.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = habitProducts[index];
                          final freq = habits.purchaseFrequency[product.id] ?? 0;
                          final isFav = favorites.contains(product.id);
                          final badgeText = freq > 0
                              ? '$freq× ${AppTranslations.t(lang, 'ordered_times')}'
                              : isFav
                                  ? AppTranslations.t(lang, 'favorite_badge')
                                  : AppTranslations.t(lang, 'essential_badge');

                          return _HabitQuickCard(
                            product: product,
                            lang: lang,
                            badgeText: badgeText,
                            onTap: () => showProductDetailSheet(
                              context: context,
                              product: product,
                              lang: lang,
                              onBuyNow: _openCart,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // 3b. Liste de courses rapide (cocher ce qu'on a déjà chez soi)
                  SliverToBoxAdapter(
                    child: _QuickChecklistSection(
                      lang: lang,
                      habits: habits,
                      missingProducts: missingChecklistProducts,
                      isExpanded: _isChecklistExpanded,
                      onToggleExpand: () => setState(
                        () => _isChecklistExpanded = !_isChecklistExpanded,
                      ),
                      onToggleItem: (productId) => ref
                          .read(shoppingHabitsProvider.notifier)
                          .toggleChecklistItem(productId),
                      onAddMissingToCart: () {
                        for (final product in missingChecklistProducts) {
                          cartNotifier.addItem(product);
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.marineBlue,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            content: Text(
                              '${missingChecklistProducts.length} ${AppTranslations.t(lang, 'added_missing_feedback')}',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                // 4. Rayons visuels clairs
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppTranslations.t(lang, 'aisles_title'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: AppColors.marineBlue,
                              ),
                            ),
                            if (hasActiveFilters)
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _selectedCategoryKey = 'all';
                                    _selectedStore = kAllStoresKey;
                                    _searchQuery = '';
                                    _showFavoritesOnly = false;
                                  });
                                },
                                child: Text(
                                  AppTranslations.t(lang, 'reset_filters'),
                                  style: const TextStyle(
                                    color: AppColors.islandGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: _aisles.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final aisle = _aisles[index];
                            final isSelected = aisle.key == _selectedCategoryKey &&
                                !_showFavoritesOnly;
                            return InkWell(
                              onTap: () => setState(() {
                                _showFavoritesOnly = false;
                                _selectedCategoryKey = aisle.key;
                              }),
                              borderRadius: BorderRadius.circular(18),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 92,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.islandGreen
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      aisle.icon,
                                      size: 24,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.islandGreen,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      AppTranslations.t(lang, aisle.key),
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.marineBlue,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                        height: 1.15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // 4b. Filtre optionnel par magasin partenaire
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          AppTranslations.t(lang, 'stores'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: availableStores.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final store = availableStores[index];
                            final isSelected = store == _selectedStore;
                            final label = store == kAllStoresKey
                                ? AppTranslations.t(lang, 'all')
                                : store;

                            return InkWell(
                              onTap: () =>
                                  setState(() => _selectedStore = store),
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.marineBlue
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (store != kAllStoresKey) ...[
                                      Icon(
                                        Icons.storefront_rounded,
                                        size: 14,
                                        color: isSelected
                                            ? AppColors.islandGreen
                                            : AppColors.marineBlue,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      label,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.marineBlue,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                // 5. Grille produits aérée à 2 colonnes
                filteredProducts.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(36),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                AppTranslations.t(
                                  lang,
                                  _showFavoritesOnly
                                      ? 'no_favorites'
                                      : 'no_results',
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.islandGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  minimumSize: const Size(160, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _selectedCategoryKey = 'all';
                                    _selectedStore = kAllStoresKey;
                                    _searchQuery = '';
                                    _showFavoritesOnly = false;
                                  });
                                },
                                child: Text(
                                  AppTranslations.t(lang, 'reset_filters'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.67,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = filteredProducts[index];
                              return ProductCard(
                                product: product,
                                lang: lang,
                                onTap: () => showProductDetailSheet(
                                  context: context,
                                  product: product,
                                  lang: lang,
                                  onBuyNow: _openCart,
                                ),
                              );
                            },
                            childCount: filteredProducts.length,
                          ),
                        ),
                      ),

                // Marge inférieure généreuse pour ne jamais masquer le dernier rang sous la barre flottante
                SliverToBoxAdapter(
                  child: SizedBox(height: totalItems > 0 ? 110 : 32),
                ),
              ],
            ),

            // 6. Barre de panier flottante & rassurante
            if (totalItems > 0)
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Material(
                  color: AppColors.islandGreen,
                  borderRadius: BorderRadius.circular(20),
                  elevation: 8,
                  shadowColor: AppColors.islandGreen.withValues(alpha: 0.35),
                  child: InkWell(
                    onTap: _openCart,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 62),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '$totalItems $itemLabel • Total GHS ${totalPrice.toStringAsFixed(2)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${AppTranslations.t(lang, 'view_cart')} →',
                              style: const TextStyle(
                                color: AppColors.marineBlue,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageMenu(String lang) {
    return PopupMenuButton<String>(
      color: AppColors.surface,
      elevation: 6,
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      onSelected: (val) => ref.read(languageProvider.notifier).setLanguage(val),
      itemBuilder: (_) => _langFlags.entries
          .map(
            (entry) => PopupMenuItem<String>(
              value: entry.key,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.value,
                    style: TextStyle(
                      fontWeight:
                          entry.key == lang ? FontWeight.w800 : FontWeight.w500,
                      color: AppColors.marineBlue,
                    ),
                  ),
                  if (entry.key == lang)
                    const Icon(
                      Icons.check_rounded,
                      color: AppColors.islandGreen,
                      size: 18,
                    ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(
              _langFlags[lang] ?? lang,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppColors.marineBlue,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.expand_more_rounded,
              size: 16,
              color: AppColors.marineBlue,
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer({
    required String lang,
    required String locationLabel,
    required int favoritesCount,
    required int ordersCount,
    required bool isLoggedIn,
  }) {
    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: isLoggedIn
                        ? AppColors.islandGreen
                        : AppColors.marineBlue,
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoggedIn
                              ? 'Ridwane & Co.'
                              : AppTranslations.t(lang, 'guest_user'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.marineBlue,
                          ),
                        ),
                        Text(
                          isLoggedIn
                              ? AppTranslations.t(lang, 'logged_user')
                              : locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!isLoggedIn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.islandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      ref.read(authProvider.notifier).signIn();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: Text(
                      AppTranslations.t(lang, 'sign_in'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.storefront_rounded,
                color: AppColors.marineBlue,
              ),
              title: Text(
                AppTranslations.t(lang, 'all'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                setState(() => _showFavoritesOnly = false);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.favorite_rounded, color: AppColors.error),
              title: Text(
                AppTranslations.t(lang, 'favorites'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: _DrawerCountBadge(count: favoritesCount),
              onTap: () {
                setState(() => _showFavoritesOnly = true);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.shopping_bag_rounded,
                color: AppColors.islandGreen,
              ),
              title: Text(
                AppTranslations.t(lang, 'my_cart'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                _openCart();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.receipt_long_rounded,
                color: AppColors.marineBlue,
              ),
              title: Text(
                AppTranslations.t(lang, 'my_orders'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: _DrawerCountBadge(count: ordersCount),
              onTap: () {
                Navigator.pop(context);
                _showOrderHistorySheet(lang);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.location_on_rounded,
                color: AppColors.marineBlue,
              ),
              title: Text(
                AppTranslations.t(lang, 'addresses'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                _openLocationPicker();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.support_agent_rounded,
                color: AppColors.marineBlue,
              ),
              title: Text(
                AppTranslations.t(lang, 'support'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            if (isLoggedIn)
              Padding(
                padding: const EdgeInsets.all(20),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: AppColors.background,
                  leading:
                      const Icon(Icons.logout_rounded, color: AppColors.error),
                  title: Text(
                    AppTranslations.t(lang, 'log_out'),
                    style: const TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    ref.read(authProvider.notifier).signOut();
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DrawerCountBadge extends StatelessWidget {
  final int count;

  const _DrawerCountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: AppColors.marineBlue,
        ),
      ),
    );
  }
}

/// Carte horizontale compacte pour "Vos essentiels habituels" (ajout en 1 clic).
class _HabitQuickCard extends ConsumerWidget {
  final Product product;
  final String lang;
  final String badgeText;
  final VoidCallback onTap;

  const _HabitQuickCard({
    required this.product,
    required this.lang,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qty = ref.watch(
      cartProvider.select((cart) => cart[product.id]?.quantity ?? 0),
    );
    final cartNotifier = ref.read(cartProvider.notifier);

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 215,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 56,
                      height: 56,
                      color: AppColors.surface,
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.eco_rounded,
                          color: AppColors.islandGreen,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                AppColors.islandGreen.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.islandGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          product.getName(lang),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.marineBlue,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GHS ${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.marineBlue,
                        ),
                      ),
                      Text(
                        product.unit,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  qty == 0
                      ? InkWell(
                          onTap: () => cartNotifier.addItem(product),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.islandGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        )
                      : Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () =>
                                    cartNotifier.removeSingleItem(product.id),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.remove_rounded,
                                    size: 16,
                                    color: AppColors.marineBlue,
                                  ),
                                ),
                              ),
                              Text(
                                '$qty',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.marineBlue,
                                ),
                              ),
                              InkWell(
                                onTap: () => cartNotifier.addItem(product),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 16,
                                    color: AppColors.islandGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Liste de courses rapide auto-évolutive : cochez ce que vous avez déjà chez vous.
class _QuickChecklistSection extends StatelessWidget {
  final String lang;
  final ShoppingHabitsState habits;
  final List<Product> missingProducts;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onToggleItem;
  final VoidCallback onAddMissingToCart;

  const _QuickChecklistSection({
    required this.lang,
    required this.habits,
    required this.missingProducts,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onToggleItem,
    required this.onAddMissingToCart,
  });

  @override
  Widget build(BuildContext context) {
    final missingCount = missingProducts.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.islandGreen.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.checklist_rounded,
                    color: AppColors.islandGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppTranslations.t(lang, 'quick_list_title'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.marineBlue,
                        ),
                      ),
                      Text(
                        AppTranslations.t(lang, 'quick_list_subtitle'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.marineBlue,
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 12),
            ...habits.quickChecklist.map((item) {
              final product = dummyProducts
                  .where((p) => p.id == item.productId)
                  .firstOrNull;
              if (product == null) return const SizedBox.shrink();

              return InkWell(
                onTap: () => onToggleItem(item.productId),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Icon(
                        item.alreadyAtHome
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: item.alreadyAtHome
                            ? AppColors.islandGreen
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${product.getName(lang)} (${product.unit})',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: item.alreadyAtHome
                                ? AppColors.textSecondary
                                : AppColors.marineBlue,
                            decoration: item.alreadyAtHome
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        item.alreadyAtHome
                            ? AppTranslations.t(lang, 'already_at_home')
                            : 'GHS ${product.price.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: item.alreadyAtHome
                              ? AppColors.islandGreen
                              : AppColors.marineBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: missingCount > 0
                      ? AppColors.marineBlue
                      : AppColors.surface,
                  foregroundColor: missingCount > 0
                      ? Colors.white
                      : AppColors.islandGreen,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: missingCount > 0 ? onAddMissingToCart : null,
                icon: Icon(
                  missingCount > 0
                      ? Icons.add_shopping_cart_rounded
                      : Icons.check_rounded,
                  size: 20,
                ),
                label: Text(
                  missingCount > 0
                      ? '${AppTranslations.t(lang, 'add_missing_to_cart')} ($missingCount)'
                      : AppTranslations.t(lang, 'all_stocked'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
