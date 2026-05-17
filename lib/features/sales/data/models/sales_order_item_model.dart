import 'package:mini_inventory_system/features/sales/domain/entities/sales_order_item.dart';

class SalesOrderItemModel extends SalesOrderItem {

  factory SalesOrderItemModel.fromEntity(SalesOrderItem item) {
    return SalesOrderItemModel(
      id: item.id,
      orderId: item.orderId,
      productId: item.productId,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      subtotal: item.subtotal,
    );
  }
  const SalesOrderItemModel({
    super.id,
    required super.orderId,
    required super.productId,
    required super.quantity,
    required super.unitPrice,
    required super.subtotal,
  });

  factory SalesOrderItemModel.fromMap(Map<String, dynamic> map) {
    return SalesOrderItemModel(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      productId: map['product_id'] as int,
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'subtotal': subtotal,
    };
  }
}
