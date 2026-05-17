import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/inventory/domain/entities/stock_movement.dart';
import 'package:mini_inventory_system/features/inventory/domain/repositories/stock_movement_repository.dart';
import 'package:mini_inventory_system/features/inventory/data/datasources/stock_movement_local_data_source.dart';
import 'package:mini_inventory_system/features/inventory/data/models/stock_movement_model.dart';

class StockMovementRepositoryImpl implements StockMovementRepository {

  StockMovementRepositoryImpl(this.localDataSource);
  final StockMovementLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<StockMovement>>> getMovementsByProduct(
    int productId,
  ) async {
    try {
      final result = await localDataSource.getMovementsByProduct(productId);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addMovement(StockMovement movement) async {
    try {
      final model = StockMovementModel.fromEntity(movement);
      await localDataSource.addMovement(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
