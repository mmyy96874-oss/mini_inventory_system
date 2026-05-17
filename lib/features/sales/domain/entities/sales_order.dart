import 'package:equatable/equatable.dart';

class SalesOrder extends Equatable {

  const SalesOrder({
    this.id,
    required this.orderNumber,
    this.customerName,
    required this.orderDate,
    required this.totalAmount,
    required this.status,
  });
  final int? id;
  final String orderNumber;
  final String? customerName;
  final String orderDate;
  final double totalAmount;
  final String status;

  SalesOrder copyWith({
    int? id,
    String? orderNumber,
    String? customerName,
    String? orderDate,
    double? totalAmount,
    String? status,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      orderDate: orderDate ?? this.orderDate,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    customerName,
    orderDate,
    totalAmount,
    status,
  ];
}
