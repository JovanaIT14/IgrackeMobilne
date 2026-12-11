import '../constants/product_categories.dart';
import '../models/catalog_filters.dart';
import '../models/product_model.dart';

final _serbianLetters =
    'a b c č ć d dž đ e f g h i j k l lj m n nj o p q r s š t u v w x y z ž'
        .split(' ');
final _serbianTokens = RegExp(r'dž|lj|nj|.', unicode: true, dotAll: true);

List<ProductModel> queryCatalog(
  Iterable<ProductModel> products, {
  String query = '',
  String? category,
  CatalogPromotion? promotion,
  CatalogFilters filters = const CatalogFilters(),
}) {
  final terms = query.toLowerCase().trim().split(RegExp(r'\s+'));
  final result = products.where((product) {
    if (category != null && product.category != category) return false;
    if (promotion == CatalogPromotion.learning &&
        product.category != ProductCategory.educational.label &&
        product.category != ProductCategory.puzzles.label) {
      return false;
    }
    if (promotion == CatalogPromotion.gifts && !product.isRecommended) {
      return false;
    }
    if (filters.minPrice != null && product.price < filters.minPrice!) {
      return false;
    }
    if (filters.maxPrice != null && product.price > filters.maxPrice!) {
      return false;
    }
    if (filters.ageGroup != null && product.ageGroup != filters.ageGroup) {
      return false;
    }
    if (filters.inStockOnly && product.stockQuantity <= 0) return false;

    final searchableText = '${product.title} ${product.description}'
        .toLowerCase();
    return terms.every(searchableText.contains);
  }).toList();

  final int Function(ProductModel, ProductModel)? compare =
      switch (filters.sort) {
        CatalogSort.defaultOrder => null,
        CatalogSort.priceAscending => (a, b) => a.price.compareTo(b.price),
        CatalogSort.priceDescending => (a, b) => b.price.compareTo(a.price),
        CatalogSort.nameAscending => (a, b) => _nameKey(
          a.title,
        ).compareTo(_nameKey(b.title)),
        CatalogSort.nameDescending => (a, b) => _nameKey(
          b.title,
        ).compareTo(_nameKey(a.title)),
      };
  if (compare != null) {
    result.sort((a, b) {
      final order = compare(a, b);
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
  }
  return result;
}

String _nameKey(String name) {
  return String.fromCharCodes(
    _serbianTokens.allMatches(name.toLowerCase()).map((match) {
      final token = match[0]!;
      final rank = _serbianLetters.indexOf(token);
      return rank < 0 ? token.runes.first + 64 : rank + 1;
    }),
  );
}
