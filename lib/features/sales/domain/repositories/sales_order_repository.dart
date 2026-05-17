import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order_item.dart';

abstract class SalesOrderRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllOrders();
  Future<Either<Failure, void>> createOrder({
    required SalesOrder order,
    required List<SalesOrderItem> items,
  });
}
