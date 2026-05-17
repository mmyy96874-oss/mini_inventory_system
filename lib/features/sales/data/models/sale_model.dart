import 'package:mini_inventory_system/features/sales/domain/entities/sale.dart';

class SaleModel extends Sale {

  factory SaleModel.fromEntity(Sale sale) {
    return SaleModel(
      id: sale.id,
      invoiceNumber: sale.invoiceNumber,
      customerName: sale.customerName,
      saleDate: sale.saleDate,
      totalAmount: sale.totalAmount,
      paymentType: sale.paymentType, // 🆕
    );
  }
  const SaleModel({
    super.id,
    required super.invoiceNumber,
    super.customerName,
    required super.saleDate,
    required super.totalAmount,
    super.paymentType = 'CASH',
  });

  factory SaleModel.fromMap(Map<String, dynamic> map) {
    return SaleModel(
      id: map['id'] as int?,
      invoiceNumber: map['invoice_number'] as String,
      customerName: map['customer_name'] as String?,
      saleDate: map['sale_date'] as String,
      totalAmount: (map['total_amount'] as num).toDouble(),
      paymentType: map['payment_type'] as String? ?? 'CASH', // 🆕
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'invoice_number': invoiceNumber,
      'customer_name': customerName,
      'sale_date': saleDate,
      'total_amount': totalAmount,
      'payment_type': paymentType, // 🆕
    };
  }
}
