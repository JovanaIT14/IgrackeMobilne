import 'package:flutter_test/flutter_test.dart';
import 'package:toyland/data/demo_products.dart';
import 'package:toyland/models/catalog_filters.dart';
import 'package:toyland/services/catalog_query.dart';

void main() {
  test('Pretraga obuhvata naziv i opis bez obzira na velika slova', () {
    expect(
      queryCatalog(demoProducts, query: '  MEDVJEDIĆ ').single.id,
      'plush-bear',
    );
    expect(
      queryCatalog(demoProducts, query: 'MAGNETNIM spojnicama').single.id,
      'wooden-train',
    );
    expect(queryCatalog(demoProducts, query: 'bez rezultata'), isEmpty);
  });

  test('Kategorija, promocija, uzrast, cijena i zalihe rade zajedno', () {
    final products = [
      for (final product in demoProducts)
        if (product.id == 'wooden-blocks')
          product.copyWith(stockQuantity: 0)
        else
          product,
    ];
    const filters = CatalogFilters(
      minPrice: 1190,
      maxPrice: 2690,
      ageGroup: '3+',
      inStockOnly: true,
    );
    final results = queryCatalog(
      products,
      query: 'drven',
      category: 'Kocke i slagalice',
      promotion: CatalogPromotion.learning,
      filters: filters,
    );
    expect(results.map((product) => product.id), ['forest-puzzle']);
    expect(
      queryCatalog(products, promotion: CatalogPromotion.gifts),
      hasLength(4),
    );
    expect(
      products.first.copyWith(isRecommended: false).isRecommended,
      isFalse,
    );
  });

  test('Sortiranje radi u oba smjera i čuva izvorni redoslijed', () {
    final original = demoProducts.map((product) => product.id).toList();
    final ascending = queryCatalog(
      demoProducts,
      filters: const CatalogFilters(sort: CatalogSort.priceAscending),
    );
    final descending = queryCatalog(
      demoProducts,
      filters: const CatalogFilters(sort: CatalogSort.priceDescending),
    );
    expect(
      ascending.map((product) => product.price),
      orderedEquals(descending.reversed.map((product) => product.price)),
    );
    expect(ascending.first.price, 1190);
    final az = queryCatalog(
      demoProducts,
      filters: const CatalogFilters(sort: CatalogSort.nameAscending),
    );
    final za = queryCatalog(
      demoProducts,
      filters: const CatalogFilters(sort: CatalogSort.nameDescending),
    );
    expect(
      az.map((product) => product.id),
      orderedEquals(za.reversed.map((product) => product.id)),
    );
    expect(
      az.indexWhere((product) => product.id == 'forest-puzzle'),
      lessThan(az.indexWhere((product) => product.id == 'wooden-train')),
    );
    expect(demoProducts.map((product) => product.id), original);
    expect(queryCatalog(demoProducts).map((product) => product.id), original);
  });
}
