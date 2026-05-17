import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order_item.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_order_repository.dart';
import 'package:mini_inventory_system/features/sales/data/datasources/sales_order_local_data_source.dart';
import 'package:mini_inventory_system/features/sales/data/models/sales_order_item_model.dart';
import 'package:mini_inventory_system/features/sales/data/models/sales_order_model.dart';

class SalesOrderRepositoryImpl implements SalesOrderRepository {

  SalesOrderRepositoryImpl(this.localDataSource);
  final SalesOrderLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllOrders() async {
    try {
      final result = await localDataSource.getAllOrders();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createOrder({
    required SalesOrder order,
    required List<SalesOrderItem> items,
  }) async {
    try {
      // ✅ استخدام fromEntity
      final orderModel = SalesOrderModel.fromEntity(order);

      final itemModels = items
          .map((item) => SalesOrderItemModel.fromEntity(item))
          .toList();

      await localDataSource.createOrder(order: orderModel, items: itemModels);

      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
