import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/inventory/domain/entities/stock_movement.dart';

abstract class StockMovementRepository {
  Future<Either<Failure, List<StockMovement>>> getMovementsByProduct(
    int productId,
  );

  Future<Either<Failure, void>> addMovement(StockMovement movement);
}
