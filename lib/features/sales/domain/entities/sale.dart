import 'package:equatable/equatable.dart';

class Sale extends Equatable { // 🆕 CASH أو CREDIT

  const Sale({
    this.id,
    required this.invoiceNumber,
    this.customerName,
    required this.saleDate,
    required this.totalAmount,
    this.paymentType = 'CASH', // ✅ افتراضي نقدي
  });
  final int? id;
  final String invoiceNumber;
  final String? customerName;
  final String saleDate;
  final double totalAmount;
  final String paymentType;

  // ✅ دوال مساعدة
  bool get isCash => paymentType == 'CASH';
  bool get isCredit => paymentType == 'CREDIT';

  Sale copyWith({
    int? id,
    String? invoiceNumber,
    String? customerName,
    String? saleDate,
    double? totalAmount,
    String? paymentType,
  }) {
    return Sale(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerName: customerName ?? this.customerName,
      saleDate: saleDate ?? this.saleDate,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentType: paymentType ?? this.paymentType,
    );
  }

  @override
  List<Object?> get props => [
    id,
    invoiceNumber,
    customerName,
    saleDate,
    totalAmount,
    paymentType,
  ];
}
