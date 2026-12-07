class WalletTransaction {
  const WalletTransaction({required this.hour, required this.amount, required this.description});
  final int hour;
  final int amount;
  final String description;
  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
      hour: json['hour'] as int, amount: json['amount'] as int,
      description: json['description'] as String);
  Map<String, dynamic> toJson() => {'hour': hour, 'amount': amount, 'description': description};
  WalletTransaction copyWith({int? hour, int? amount, String? description}) => WalletTransaction(
      hour: hour ?? this.hour, amount: amount ?? this.amount, description: description ?? this.description);
}