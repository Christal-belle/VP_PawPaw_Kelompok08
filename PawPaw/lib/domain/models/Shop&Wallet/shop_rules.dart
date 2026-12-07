abstract final class ShopRules {
  static const initialBalance = 100;
  static const initialBiscuits = 2;
  static const capacity = 10;
  static const minQuantity = 1;
  static const maxQuantity = 5;
  static const maxBalls = 1;
  static const walletHistoryLimit = 20;
  static const floatingPricePercent = 10;
  static int floatingPrice(int basePrice, {required bool increase}) =>
      (basePrice * (100 + (increase ? floatingPricePercent : -floatingPricePercent)) / 100).round();
  static int resalePrice(int price) => price ~/ 2;
}
