enum CatalogSort {
  defaultOrder('Podrazumijevani redoslijed'),
  priceAscending('Cijena rastuće'),
  priceDescending('Cijena opadajuće'),
  nameAscending('Naziv od A do Z'),
  nameDescending('Naziv od Z do A');

  const CatalogSort(this.label);

  final String label;
}

enum CatalogPromotion {
  learning('Učenje kroz igru'),
  gifts('Preporučeno za poklon');

  const CatalogPromotion(this.label);

  final String label;
}

class CatalogFilters {
  const CatalogFilters({
    this.minPrice,
    this.maxPrice,
    this.ageGroup,
    this.inStockOnly = false,
    this.sort = CatalogSort.defaultOrder,
  });

  final double? minPrice;
  final double? maxPrice;
  final String? ageGroup;
  final bool inStockOnly;
  final CatalogSort sort;

  int get activeCount =>
      (minPrice != null || maxPrice != null ? 1 : 0) +
      (ageGroup != null ? 1 : 0) +
      (inStockOnly ? 1 : 0) +
      (sort != CatalogSort.defaultOrder ? 1 : 0);
}
