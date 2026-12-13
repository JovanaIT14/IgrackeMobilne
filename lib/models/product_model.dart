import 'dart:typed_data';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.imagePath,
    required this.stockQuantity,
    required this.ageGroup,
    this.isRecommended = false,
    this.isFeatured = false,
    this.imageBytes,
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String imagePath;
  final int stockQuantity;
  final String ageGroup;
  final bool isRecommended;
  final bool isFeatured;
  final Uint8List? imageBytes;

  ProductModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? category,
    String? imagePath,
    int? stockQuantity,
    String? ageGroup,
    bool? isRecommended,
    bool? isFeatured,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      ageGroup: ageGroup ?? this.ageGroup,
      isRecommended: isRecommended ?? this.isRecommended,
      isFeatured: isFeatured ?? this.isFeatured,
      imageBytes: imagePath == null ? imageBytes : null,
    );
  }
}
