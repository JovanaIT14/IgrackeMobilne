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
    //ucenje kroz igru
    if (promotion == CatalogPromotion.learning &&
        product.category != ProductCategory.educational.label &&
        product.category != ProductCategory.puzzles.label) {
      return false;
    }
    //pronadji savrsen poklon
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

  if (filters.sort == CatalogSort.defaultOrder) return result;

  result.sort((a, b) {
    int order;
    switch (filters.sort) {
      case CatalogSort.defaultOrder:
        return 0;
      case CatalogSort.priceAscending:
        order = a.price.compareTo(b.price);
        break;
      case CatalogSort.priceDescending:
        order = b.price.compareTo(a.price);
        break;
      case CatalogSort.nameAscending:
        order = _nameKey(a.title).compareTo(_nameKey(b.title));
        break;
      case CatalogSort.nameDescending:
        order = _nameKey(b.title).compareTo(_nameKey(a.title));
        break;
    }
    return order == 0 ? a.id.compareTo(b.id) : order;
  });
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
