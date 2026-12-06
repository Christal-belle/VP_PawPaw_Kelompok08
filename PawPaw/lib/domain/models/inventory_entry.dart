import 'item.dart';

class InventoryEntry {
  const InventoryEntry({required this.item, required this.quantity});
  final Item item;
  final int quantity;
  InventoryEntry copyWith({Item? item, int? quantity}) => InventoryEntry(
      item: item ?? this.item, quantity: quantity ?? this.quantity);
}