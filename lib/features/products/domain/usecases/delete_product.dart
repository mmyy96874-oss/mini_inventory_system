import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/products/domain/repositories/product_repository.dart';

// ✅ Type = void
class DeleteProduct implements UseCase<void, int> {

  DeleteProduct(this.repository);
  final ProductRepository repository;

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (params <= 0) {
      return const Left(ValidationFailure('معرف المنتج غير صالح'));
    }

    return await repository.deleteProduct(params);
  }
}
