import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_order_repository.dart';

// ✅ يرث من UseCase
class GetAllSalesOrders
    implements UseCase<List<Map<String, dynamic>>, NoParams> {

  GetAllSalesOrders(this.repository);
  final SalesOrderRepository repository;

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> call(
    NoParams params,
  ) async {
    return await repository.getAllOrders();
  }
}
