import 'package:equatable/equatable.dart';

class SalesOrderItem extends Equatable {

  const SalesOrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });
  final int? id;
  final int orderId;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  SalesOrderItem copyWith({
    int? id,
    int? orderId,
    int? productId,
    int? quantity,
    double? unitPrice,
    double? subtotal,
  }) {
    return SalesOrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    productId,
    quantity,
    unitPrice,
    subtotal,
  ];
}
