import 'package:equatable/equatable.dart';

class Quotation extends Equatable {

  const Quotation({
    this.id,
    required this.quotationNumber,
    this.customerName,
    required this.quotationDate,
    required this.totalAmount,
    required this.status,
  });
  final int? id;
  final String quotationNumber;
  final String? customerName;
  final String quotationDate;
  final double totalAmount;
  final String status;

  Quotation copyWith({
    int? id,
    String? quotationNumber,
    String? customerName,
    String? quotationDate,
    double? totalAmount,
    String? status,
  }) {
    return Quotation(
      id: id ?? this.id,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      customerName: customerName ?? this.customerName,
      quotationDate: quotationDate ?? this.quotationDate,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    id,
    quotationNumber,
    customerName,
    quotationDate,
    totalAmount,
    status,
  ];
}
