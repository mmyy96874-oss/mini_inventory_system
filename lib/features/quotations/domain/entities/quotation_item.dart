import 'package:equatable/equatable.dart';

class QuotationItem extends Equatable {

  const QuotationItem({
    this.id,
    required this.quotationId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });
  final int? id;
  final int quotationId;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  QuotationItem copyWith({
    int? id,
    int? quotationId,
    int? productId,
    int? quantity,
    double? unitPrice,
    double? subtotal,
  }) {
    return QuotationItem(
      id: id ?? this.id,
      quotationId: quotationId ?? this.quotationId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  List<Object?> get props => [
    id,
    quotationId,
    productId,
    quantity,
    unitPrice,
    subtotal,
  ];
}
