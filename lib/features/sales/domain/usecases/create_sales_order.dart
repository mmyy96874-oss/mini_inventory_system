import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order_item.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_order_repository.dart';

class CreateSalesOrderParams {

  const CreateSalesOrderParams({required this.order, required this.items});
  final SalesOrder order;
  final List<SalesOrderItem> items;
}

// ✅ يرث من UseCase
class CreateSalesOrder implements UseCase<void, CreateSalesOrderParams> {

  CreateSalesOrder(this.repository);
  final SalesOrderRepository repository;

  @override
  Future<Either<Failure, void>> call(CreateSalesOrderParams params) async {
    if (params.items.isEmpty) {
      return const Left(ValidationFailure('يجب إضافة منتج واحد على الأقل'));
    }

    if (params.order.totalAmount <= 0) {
      return const Left(ValidationFailure('إجمالي أمر البيع غير صالح'));
    }

    return await repository.createOrder(
      order: params.order,
      items: params.items,
    );
  }
}
