import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/core/utils/validators.dart';
import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';
import 'package:mini_inventory_system/features/categories/domain/repositories/category_repository.dart';

// ✅ Type = Category فقط
class AddCategory implements UseCase<Category, Category> {

  AddCategory(this.repository);
  final CategoryRepository repository;

  @override
  Future<Either<Failure, Category>> call(Category params) async {
    if (!Validators.isTextValid(params.name)) {
      return const Left(ValidationFailure('اسم التصنيف مطلوب'));
    }

    return await repository.addCategory(params);
  }
}
