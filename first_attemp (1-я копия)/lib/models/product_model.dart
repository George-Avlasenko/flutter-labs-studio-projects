class ProductModel {
  final String id;
  final String name;
  final double price;
  final String imagePath;
  final String location;
  final int reviewCount;
  final String description;
  final bool isLiked;
  final String? badge;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imagePath,
    required this.location,
    this.reviewCount = 0,
    this.description = '',
    this.isLiked = false,
    this.badge,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  ProductModel copyWith({
    String? id,
    String? name,
    double? price,
    String? imagePath,
    String? location,
    int? reviewCount,
    String? description,
    bool? isLiked,
    String? badge,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imagePath: imagePath ?? this.imagePath,
      location: location ?? this.location,
      reviewCount: reviewCount ?? this.reviewCount,
      description: description ?? this.description,
      isLiked: isLiked ?? this.isLiked,
      badge: badge ?? this.badge,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imagePath': imagePath,
      'location': location,
      'reviewCount': reviewCount,
      'description': description,
      'isLiked': isLiked,
      'badge': badge,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      imagePath: map['imagePath'] as String,
      location: map['location'] as String,
      reviewCount: map['reviewCount'] as int,
      description: map['description'] as String,
      isLiked: map['isLiked'] as bool,
      badge: map['badge'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}



