import '../data/demo_products.dart';
import '../models/product_model.dart';

abstract interface class ProductsService {
  Future<List<ProductModel>> fetchProducts();
}

class DemoProductsService implements ProductsService {
  const DemoProductsService();

  @override
  Future<List<ProductModel>> fetchProducts() async => demoProducts;
}
