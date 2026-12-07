import 'item.dart';
final class ItemCatalog {
  static final Map<String, Item> _items = {
    'biskuit': Item.fromJson({'id': 'biskuit', 'name': 'Biskuit', 'price': 10, 'type': 'food', 'hunger': 15}),
    'ikan_bakar': Item.fromJson({'id': 'ikan_bakar', 'name': 'Ikan Bakar', 'price': 25, 'type': 'food', 'hunger': 35}),
    'obat': Item.fromJson({'id': 'obat', 'name': 'Obat', 'price': 40, 'type': 'medicine'}),
    'vitamin': Item.fromJson({'id': 'vitamin', 'name': 'Vitamin', 'price': 35, 'type': 'supplement'}),
    'bola': Item.fromJson({'id': 'bola', 'name': 'Bola', 'price': 30, 'type': 'toy'}),
  };
  static Item byId(String id) => _items[id] ?? (throw ArgumentError.value(id, 'id'));
}