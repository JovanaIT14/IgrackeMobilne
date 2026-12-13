import '../data/demo_products.dart';
import '../models/product_model.dart';

abstract interface class ProductsService {
  Future<List<ProductModel>> fetchProducts();
  void saveProducts(List<ProductModel> products);
}

class DemoProductsService implements ProductsService {
  List<ProductModel> _products = [
    for (var index = 0; index < demoProducts.length; index++)
      demoProducts[index].copyWith(isFeatured: index < 4),
  ];

  @override
  Future<List<ProductModel>> fetchProducts() async => _products;

  @override
  void saveProducts(List<ProductModel> products) {
    _products = List.unmodifiable(products);
  }
}
