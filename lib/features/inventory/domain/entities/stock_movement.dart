import 'package:equatable/equatable.dart';

class StockMovement extends Equatable {

  const StockMovement({
    this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
    required this.remainingQuantity,
  });
  final int? id;
  final int productId;
  final String type;
  final int quantity;
  final String date;
  final int remainingQuantity;

  StockMovement copyWith({
    int? id,
    int? productId,
    String? type,
    int? quantity,
    String? date,
    int? remainingQuantity,
  }) {
    return StockMovement(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      date: date ?? this.date,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    type,
    quantity,
    date,
    remainingQuantity,
  ];
}
