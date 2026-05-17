import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/categories/domain/repositories/category_repository.dart';

// ✅ Type = void
class DeleteCategory implements UseCase<void, int> {

  DeleteCategory(this.repository);
  final CategoryRepository repository;

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (params <= 0) {
      return const Left(ValidationFailure('معرف التصنيف غير صالح'));
    }

    return await repository.deleteCategory(params);
  }
}
