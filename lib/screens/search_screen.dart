import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/catalog_filters.dart';
import '../models/product_model.dart';
import '../providers/products_provider.dart';
import '../services/catalog_query.dart';
import '../widgets/catalog/catalog_product_grid.dart';
import '../widgets/catalog/catalog_search_bar.dart';
import '../widgets/catalog/category_filter.dart';
import '../widgets/catalog/empty_products_view.dart';
import '../widgets/catalog/filter_bottom_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategory, this.initialPromotion});

  final String? initialCategory;
  final CatalogPromotion? initialPromotion;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  late String? _category = widget.initialCategory;
  late CatalogPromotion? _promotion = widget.initialPromotion;
  CatalogFilters _filters = const CatalogFilters();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _reset() {
    _searchController.clear();
    setState(() {
      _category = null;
      _promotion = null;
      _filters = const CatalogFilters();
    });
  }

  Future<void> _openFilters(List<ProductModel> products) async {
    _searchFocus.unfocus();
    var maxPrice = 100.0;
    for (final product in products) {
      if (product.price > maxPrice) {
        maxPrice = (product.price / 100).ceil() * 100.0;
      }
    }
    final agesByGroup = <String, int>{};
    for (final product in products) {
      final group = product.ageGroup;
      final age = int.tryParse(group.split('+').first);
      if (age != null) agesByGroup[group] = age;
    }
    final ageGroups = agesByGroup.keys.toList();
    ageGroups.sort((a, b) => agesByGroup[a]!.compareTo(agesByGroup[b]!));
    final filters = await showModalBottomSheet<CatalogFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => FilterBottomSheet(
        filters: _filters,
        maxPrice: maxPrice,
        ageGroups: ageGroups,
      ),
    );
    if (mounted && filters != null) setState(() => _filters = filters);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final products = context.watch<ProductsProvider>().products;
    final text = Theme.of(context).textTheme;
    final activeFilters = _filters.activeCount;
    final promotion = _promotion;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: Text('Katalog', style: text.headlineMedium),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: CatalogSearchBar(
                      controller: _searchController,
                      focusNode: _searchFocus,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Filteri i sortiranje',
                    onPressed: () => _openFilters(products),
                    icon: Badge(
                      isLabelVisible: activeFilters > 0,
                      label: Text('$activeFilters'),
                      child: const Icon(Icons.tune),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CategoryFilter(
                selectedCategory: _category,
                onChanged: (value) => setState(() => _category = value),
              ),
              if (promotion != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text(promotion.label),
                    backgroundColor: AppColors.lightLavender,
                    deleteButtonTooltipMessage: 'Ukloni promotivni filter',
                    onDeleted: () => setState(() => _promotion = null),
                  ),
                ),
              const SizedBox(height: 12),
              ValueListenableBuilder(
                valueListenable: _searchController,
                builder: (context, value, _) {
                  final results = queryCatalog(
                    products,
                    query: value.text,
                    category: _category,
                    promotion: _promotion,
                    filters: _filters,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Pronađeno proizvoda: ${results.length}',
                          style: text.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (results.isEmpty)
                        EmptyProductsView(onReset: _reset)
                      else
                        CatalogProductGrid(products: results),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
