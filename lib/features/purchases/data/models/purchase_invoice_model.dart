import '../../domain/entities/purchase_invoice.dart';

class PurchaseInvoiceModel extends PurchaseInvoice {
  const PurchaseInvoiceModel({
    super.id,
    required super.invoiceNumber,
    super.supplierId,
    super.supplierName,
    required super.purchaseDate,
    required super.totalAmount,
    super.paymentType = 'CASH',
    super.createdAt,
  });

  factory PurchaseInvoiceModel.fromMap(Map<String, dynamic> map) {
    return PurchaseInvoiceModel(
      id: map['id'] as int?,
      invoiceNumber: map['invoice_number'] as String,
      supplierId: map['supplier_id'] as int?,
      supplierName: map['supplier_name'] as String?,
      purchaseDate: map['purchase_date'] as String,
      totalAmount: (map['total_amount'] as num).toDouble(),
      paymentType: map['payment_type'] as String? ?? 'CASH',
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'invoice_number': invoiceNumber,
      'supplier_id': supplierId,
      'supplier_name': supplierName,
      'purchase_date': purchaseDate,
      'total_amount': totalAmount,
      'payment_type': paymentType,
      'created_at': createdAt,
    };
  }

  factory PurchaseInvoiceModel.fromEntity(PurchaseInvoice invoice) {
    return PurchaseInvoiceModel(
      id: invoice.id,
      invoiceNumber: invoice.invoiceNumber,
      supplierId: invoice.supplierId,
      supplierName: invoice.supplierName,
      purchaseDate: invoice.purchaseDate,
      totalAmount: invoice.totalAmount,
      paymentType: invoice.paymentType,
      createdAt: invoice.createdAt,
    );
  }
}