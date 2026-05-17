import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale_item.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_repository.dart';

class CreateSaleParams {

  const CreateSaleParams({required this.sale, required this.items});
  final Sale sale;
  final List<SaleItem> items;
}

// ✅ Type = void
class CreateSale implements UseCase<void, CreateSaleParams> {

  CreateSale(this.repository);
  final SalesRepository repository;

  @override
  Future<Either<Failure, void>> call(CreateSaleParams params) async {
    if (params.items.isEmpty) {
      return const Left(
        ValidationFailure('يجب إضافة منتج واحد على الأقل للفاتورة'),
      );
    }

    if (params.sale.totalAmount <= 0) {
      return const Left(ValidationFailure('إجمالي الفاتورة غير صالح'));
    }

    for (final item in params.items) {
      if (item.productId <= 0) {
        return const Left(ValidationFailure('المنتج غير صالح'));
      }

      if (item.quantity <= 0) {
        return const Left(ValidationFailure('كمية المنتج غير صالحة'));
      }

      if (item.unitPrice < 0) {
        return const Left(ValidationFailure('سعر المنتج غير صالح'));
      }
    }

    return await repository.createSale(sale: params.sale, items: params.items);
  }
}
