import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_repository.dart';

// ✅ يرث من UseCase
class CreateSaleFromQuotation implements UseCase<void, int> {

  CreateSaleFromQuotation(this.repository);
  final SalesRepository repository;

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (params <= 0) {
      return const Left(ValidationFailure('معرف عرض السعر غير صالح'));
    }

    return await repository.createSaleFromQuotation(params);
  }
}
