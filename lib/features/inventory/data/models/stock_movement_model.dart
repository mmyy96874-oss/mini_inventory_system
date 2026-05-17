import 'package:mini_inventory_system/features/inventory/domain/entities/stock_movement.dart';

class StockMovementModel extends StockMovement {

  factory StockMovementModel.fromEntity(StockMovement movement) {
    return StockMovementModel(
      id: movement.id,
      productId: movement.productId,
      type: movement.type,
      quantity: movement.quantity,
      date: movement.date,
      remainingQuantity: movement.remainingQuantity,
    );
  }
  const StockMovementModel({
    super.id,
    required super.productId,
    required super.type,
    required super.quantity,
    required super.date,
    required super.remainingQuantity,
  });

  factory StockMovementModel.fromMap(Map<String, dynamic> map) {
    return StockMovementModel(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      type: map['type'] as String,
      quantity: map['quantity'] as int,
      date: map['date'] as String,
      remainingQuantity: map['remaining_quantity'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'type': type,
      'quantity': quantity,
      'date': date,
      'remaining_quantity': remainingQuantity,
    };
  }
}
