import '../../domain/entities/product.dart';

class ProductModel {
  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String thumbnail;
  final double rating;
  final String brand;
  final int stock;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.thumbnail,
    required this.rating,
    required this.brand,
    required this.stock,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      brand: json['brand'] as String? ?? '',
      stock: json['stock'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'thumbnail': thumbnail,
      'rating': rating,
      'brand': brand,
      'stock': stock,
    };
  }

  Product toEntity() {
    return Product(
      id: id,
      title: title,
      description: description,
      price: price,
      category: category,
      thumbnail: thumbnail,
      rating: rating,
      brand: brand,
      stock: stock,
    );
  }
}
