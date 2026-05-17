import 'package:equatable/equatable.dart';

class Supplier extends Equatable {
  final int? id;
  final String name;
  final String phone;
  final String? address;
  final String? email;
  final double balance;
  final String? createdAt;

  const Supplier({
    this.id,
    required this.name,
    required this.phone,
    this.address,
    this.email,
    this.balance = 0.0,
    this.createdAt,
  });

  Supplier copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    String? email,
    double? balance,
    String? createdAt,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, address, email, balance, createdAt];
}