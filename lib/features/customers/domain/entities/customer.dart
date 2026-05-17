import 'package:equatable/equatable.dart';

class Customer extends Equatable {

  const Customer({
    this.id,
    required this.name,
    required this.phone,
    this.address,
    required this.creditLimit,
    this.currentBalance = 0.0,
    this.createdAt,
  });
  final int? id;
  final String name;
  final String phone;
  final String? address;
  final double creditLimit;
  final double currentBalance;
  final String? createdAt;

  // ✅ نسخة من العميل مع تحديث الرصيد (للنسخ بسهولة)
  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    double? creditLimit,
    double? currentBalance,
    String? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      creditLimit: creditLimit ?? this.creditLimit,
      currentBalance: currentBalance ?? this.currentBalance,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ✅ دالة مساعدة: هل تجاوز سقف الدين؟
  bool get isOverCreditLimit => currentBalance > creditLimit;

  // ✅ دالة مساعدة: الرصيد المتبقي
  double get remainingCredit => creditLimit - currentBalance;

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    address,
    creditLimit,
    currentBalance,
    createdAt,
  ];
}
