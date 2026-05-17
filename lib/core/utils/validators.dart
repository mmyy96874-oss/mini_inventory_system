class Validators {
  // ================= النصوص =================
  static bool isTextValid(String value) {
    return value.trim().isNotEmpty;
  }

  // ================= الأسعار =================
  static bool isPriceValid(double value) {
    return value >= 0;
  }

  // ================= الكميات =================
  static bool isQuantityValid(int value) {
    return value >= 0;
  }

  // ================= العملاء =================
  static bool isPhoneValid(String value) {
    return value.trim().isNotEmpty;
  }

  static bool isCreditLimitValid(double value) {
    return value >= 0;
  }

  // ================= المخزون =================
  static bool isStockAvailable(int requested, int available) {
    return available >= requested;
  }

  static bool isStockSufficient(int requested, int currentStock) {
    return currentStock >= requested;
  }

  // ================= المبيعات =================
  static bool isQuantityPositive(int value) {
    return value > 0;
  }

  static bool isSubtotalValid(double unitPrice, int quantity) {
    return unitPrice >= 0 && quantity > 0;
  }
}
