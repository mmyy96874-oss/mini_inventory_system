import 'package:equatable/equatable.dart';

class PurchaseInvoice extends Equatable {
  final int? id;
  final String invoiceNumber;
  final int? supplierId;
  final String? supplierName;
  final String purchaseDate;
  final double totalAmount;
  final String paymentType;
  final String? createdAt;

  const PurchaseInvoice({
    this.id,
    required this.invoiceNumber,
    this.supplierId,
    this.supplierName,
    required this.purchaseDate,
    required this.totalAmount,
    this.paymentType = 'CASH',
    this.createdAt,
  });

  bool get isCash => paymentType == 'CASH';
  bool get isCredit => paymentType == 'CREDIT';

  PurchaseInvoice copyWith({
    int? id,
    String? invoiceNumber,
    int? supplierId,
    String? supplierName,
    String? purchaseDate,
    double? totalAmount,
    String? paymentType,
    String? createdAt,
  }) {
    return PurchaseInvoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentType: paymentType ?? this.paymentType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, invoiceNumber, supplierId, supplierName, purchaseDate, totalAmount, paymentType, createdAt];
}