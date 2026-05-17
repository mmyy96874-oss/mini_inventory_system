import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/inventory/domain/entities/stock_movement.dart';
import 'package:mini_inventory_system/features/inventory/domain/repositories/stock_movement_repository.dart';

// ✅ Type = List<StockMovement>
class GetMovementsByProduct implements UseCase<List<StockMovement>, int> {

  GetMovementsByProduct(this.repository);
  final StockMovementRepository repository;

  @override
  Future<Either<Failure, List<StockMovement>>> call(int params) async {
    if (params <= 0) {
      return const Left(ValidationFailure('معرف المنتج غير صالح'));
    }

    return await repository.getMovementsByProduct(params);
  }
}
