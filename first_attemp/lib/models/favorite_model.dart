import 'package:hive/hive.dart';

class FavoriteModel extends HiveObject {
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

class FavoriteModelAdapter extends TypeAdapter<FavoriteModel> {
  @override
  final int typeId = 3;

  @override
  FavoriteModel read(BinaryReader reader) {
    return FavoriteModel(
      id: reader.readString(),
      userId: reader.readString(),
      productId: reader.readString(),
      addedAt: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.userId);
    writer.writeString(obj.productId);
    writer.writeString(obj.addedAt.toIso8601String());
  }
}


