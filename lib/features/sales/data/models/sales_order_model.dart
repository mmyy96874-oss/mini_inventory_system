import 'package:mini_inventory_system/features/sales/domain/entities/sales_order.dart';

class SalesOrderModel extends SalesOrder {

  factory SalesOrderModel.fromEntity(SalesOrder salesOrder) {
    return SalesOrderModel(
      id: salesOrder.id,
      orderNumber: salesOrder.orderNumber,
      customerName: salesOrder.customerName,
      orderDate: salesOrder.orderDate,
      totalAmount: salesOrder.totalAmount,
      status: salesOrder.status,
    );
  }
  const SalesOrderModel({
    super.id,
    required super.orderNumber,
    super.customerName,
    required super.orderDate,
    required super.totalAmount,
    required super.status,
  });

  factory SalesOrderModel.fromMap(Map<String, dynamic> map) {
    return SalesOrderModel(
      id: map['id'] as int?,
      orderNumber: map['order_number'] as String,
      customerName: map['customer_name'] as String?,
      orderDate: map['order_date'] as String,
      totalAmount: (map['total_amount'] as num).toDouble(),
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'order_number': orderNumber,
      'customer_name': customerName,
      'order_date': orderDate,
      'total_amount': totalAmount,
      'status': status,
    };
  }
}
