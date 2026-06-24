/// Represents a single menu item available at a Fuoco branch.
///
/// This model is a superset of the existing `lib/models/food_item.dart`
/// class — you can use it as a drop-in replacement or keep both and map
/// between them in your providers.
class FoodItemModel {
  const FoodItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isAvailable = true,
    this.isPopular = false,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.soldCount = 0,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  /// Category slug, e.g. `"burger"`, `"pizza"`, `"appetizers"`.
  final String category;

  final bool isAvailable;
  final bool isPopular;
  final double rating;
  final int reviewsCount;
  final int soldCount;

  // ──────────────────────────────────────────────
  // Serialisation
  // ──────────────────────────────────────────────

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    return FoodItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String? ?? json['image_url'] as String? ?? '',
      category: json['category'] as String? ?? '',
      isAvailable:
          json['isAvailable'] as bool? ?? json['is_available'] as bool? ?? true,
      isPopular:
          json['isPopular'] as bool? ?? json['is_popular'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviewsCount'] as int? ??
          json['reviews_count'] as int? ??
          0,
      soldCount:
          json['soldCount'] as int? ?? json['sold_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'category': category,
        'isAvailable': isAvailable,
        'isPopular': isPopular,
        'rating': rating,
        'reviewsCount': reviewsCount,
        'soldCount': soldCount,
      };

  FoodItemModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    bool? isAvailable,
    bool? isPopular,
    double? rating,
    int? reviewsCount,
    int? soldCount,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isAvailable: isAvailable ?? this.isAvailable,
      isPopular: isPopular ?? this.isPopular,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      soldCount: soldCount ?? this.soldCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FoodItemModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'FoodItemModel(id: $id, name: $name, price: $price)';
}
