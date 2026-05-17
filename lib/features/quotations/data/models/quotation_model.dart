import 'package:mini_inventory_system/features/quotations/domain/entities/quotation.dart';

class QuotationModel extends Quotation {

  factory QuotationModel.fromEntity(Quotation quotation) {
    return QuotationModel(
      id: quotation.id,
      quotationNumber: quotation.quotationNumber,
      customerName: quotation.customerName,
      quotationDate: quotation.quotationDate,
      totalAmount: quotation.totalAmount,
      status: quotation.status,
    );
  }
  const QuotationModel({
    super.id,
    required super.quotationNumber,
    super.customerName,
    required super.quotationDate,
    required super.totalAmount,
    required super.status,
  });

  factory QuotationModel.fromMap(Map<String, dynamic> map) {
    return QuotationModel(
      id: map['id'] as int?,
      quotationNumber: map['quotation_number'] as String,
      customerName: map['customer_name'] as String?,
      quotationDate: map['quotation_date'] as String,
      totalAmount: (map['total_amount'] as num).toDouble(),
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'quotation_number': quotationNumber,
      'customer_name': customerName,
      'quotation_date': quotationDate,
      'total_amount': totalAmount,
      'status': status,
    };
  }
}
