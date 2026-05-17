import 'package:mini_inventory_system/features/quotations/domain/entities/quotation_item.dart';

class QuotationItemModel extends QuotationItem {

  factory QuotationItemModel.fromEntity(QuotationItem item) {
    return QuotationItemModel(
      id: item.id,
      quotationId: item.quotationId,
      productId: item.productId,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      subtotal: item.subtotal,
    );
  }
  const QuotationItemModel({
    super.id,
    required super.quotationId,
    required super.productId,
    required super.quantity,
    required super.unitPrice,
    required super.subtotal,
  });

  factory QuotationItemModel.fromMap(Map<String, dynamic> map) {
    return QuotationItemModel(
      id: map['id'] as int?,
      quotationId: map['quotation_id'] as int,
      productId: map['product_id'] as int,
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'quotation_id': quotationId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'subtotal': subtotal,
    };
  }
}
