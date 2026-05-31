// models/pizza_entity.dart
class PizzaEntity {
  int? id;
  String name;
  String flavor;
  double price;
  String restaurant;

  PizzaEntity({
    this.id,
    required this.name,
    required this.flavor,
    required this.price,
    required this.restaurant,
  });

  factory PizzaEntity.fromMap(Map<String, dynamic> m) => PizzaEntity(
    id: m['id'] as int?,
    name: m['name'] as String,
    flavor: m['flavor'] as String,
    price: (m['price'] as num).toDouble(),
    restaurant: m['restaurant'] as String,
  );

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'flavor': flavor,
      'price': price,
      'restaurant': restaurant,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  @override
  String toString() =>
      'PizzaEntity(id:$id, name:$name, flavor:$flavor, price:$price, rest:$restaurant)';
}
