import '../../domain/entities/supplier.dart';

class SupplierModel extends Supplier {
  const SupplierModel({
    super.id,
    required super.name,
    required super.phone,
    super.address,
    super.email,
    super.balance = 0.0,
    super.createdAt,
  });

  factory SupplierModel.fromMap(Map<String, dynamic> map) {
    return SupplierModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String?,
      email: map['email'] as String?,
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'email': email,
      'balance': balance,
      'created_at': createdAt,
    };
  }

  factory SupplierModel.fromEntity(Supplier supplier) {
    return SupplierModel(
      id: supplier.id,
      name: supplier.name,
      phone: supplier.phone,
      address: supplier.address,
      email: supplier.email,
      balance: supplier.balance,
      createdAt: supplier.createdAt,
    );
  }
}