import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';
import 'package:mini_inventory_system/features/categories/domain/repositories/category_repository.dart';
import 'package:mini_inventory_system/features/categories/data/datasources/category_local_data_source.dart';
import 'package:mini_inventory_system/features/categories/data/models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {

  CategoryRepositoryImpl(this.localDataSource);
  final CategoryLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      final result = await localDataSource.getCategories();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Category>> addCategory(Category category) async {
    try {
      // ✅ استخدام fromEntity
      final model = CategoryModel.fromEntity(category);
      final result = await localDataSource.addCategory(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async {
    try {
      // ✅ استخدام fromEntity
      final model = CategoryModel.fromEntity(category);
      final result = await localDataSource.updateCategory(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(int id) async {
    try {
      await localDataSource.deleteCategory(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
