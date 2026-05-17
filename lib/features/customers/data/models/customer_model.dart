import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';

class CustomerModel extends Customer {

  factory CustomerModel.fromEntity(Customer customer) {
    return CustomerModel(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      address: customer.address,
      creditLimit: customer.creditLimit,
      currentBalance: customer.currentBalance,
      createdAt: customer.createdAt,
    );
  }
  const CustomerModel({
    super.id,
    required super.name,
    required super.phone,
    super.address,
    required super.creditLimit,
    required super.currentBalance,
    super.createdAt,
  });

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String?,
      creditLimit: (map['credit_limit'] as num).toDouble(),
      currentBalance: (map['current_balance'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'credit_limit': creditLimit,
      'current_balance': currentBalance,
      'created_at': createdAt,
    };
  }
}
