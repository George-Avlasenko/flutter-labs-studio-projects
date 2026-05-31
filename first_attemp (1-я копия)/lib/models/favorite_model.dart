class FavoriteModel {
  final String id;
  final String userId;
  final String productId;
  final DateTime addedAt;

  FavoriteModel({
    required this.id,
    required this.userId,
    required this.productId,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'productId': productId,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      productId: map['productId'] as String,
      addedAt: DateTime.parse(map['addedAt'] as String),
    );
  }
}



