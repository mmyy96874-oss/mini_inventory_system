import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<Category>>> getCategories();

  Future<Either<Failure, Category>> addCategory(Category category);

  Future<Either<Failure, Category>> updateCategory(Category category);

  Future<Either<Failure, void>> deleteCategory(int id);
}
