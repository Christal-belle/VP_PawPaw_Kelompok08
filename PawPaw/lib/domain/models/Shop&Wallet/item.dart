import 'shop_rules.dart';

enum ItemType { food, medicine, supplement, toy }

class Item {
  const Item({required this.id, required this.name, required this.price,
    required this.type, this.hunger = 0, this.happiness = 0, this.energy = 0});

  final String id;
  final String name;
  final int price;
  final ItemType type;
  final int hunger;
  final int happiness;
  final int energy;

  static const medicineHunger = 30;
  static const medicineHappiness = 30;
  static const vitaminEnergy = 40;
  static const ballPlayHappiness = 25;

  factory Item.fromJson(Map<String, dynamic> json) {
    final type = ItemType.values.byName(json['type'] as String);
    return Item(id: json['id'] as String, name: json['name'] as String,
        price: json['price'] as int, type: type,
        hunger: type == ItemType.medicine ? medicineHunger : (json['hunger'] as int? ?? 0),
        happiness: type == ItemType.medicine ? medicineHappiness : 0,
        energy: type == ItemType.supplement ? vitaminEnergy : 0);
  }

  int get sellPrice => ShopRules.resalePrice(price);
  String get effect => switch (type) {
    ItemType.food => 'Lapar −$hunger',
    ItemType.medicine => 'Lapar −$hunger, Senang +$happiness; hanya saat Sakit',
    ItemType.supplement => 'Energi +$energy; sekali per peliharaan per hari',
    ItemType.toy => 'Main: Senang +$ballPlayHappiness; tidak habis, maksimal ${ShopRules.maxBalls}',
  };

  Item copyWith({String? id, String? name, int? price, ItemType? type,
    int? hunger, int? happiness, int? energy}) => Item(
      id: id ?? this.id, name: name ?? this.name, price: price ?? this.price,
      type: type ?? this.type, hunger: hunger ?? this.hunger,
      happiness: happiness ?? this.happiness, energy: energy ?? this.energy);
}