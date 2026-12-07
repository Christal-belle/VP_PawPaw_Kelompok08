class RewardResult {
  const RewardResult({required this.coins, required this.itemId});
  final int coins;
  final String? itemId;

  RewardResult copyWith({int? coins, String? Function()? itemId}) =>
      RewardResult(
        coins: coins ?? this.coins,
        itemId: itemId != null ? itemId() : this.itemId,
      );

  factory RewardResult.fromMap(Map<String, dynamic> map) =>
      RewardResult(coins: map['coins'] as int, itemId: map['item'] as String?);
}
