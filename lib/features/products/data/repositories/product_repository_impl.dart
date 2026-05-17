import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/repositories/product_repository.dart';
import 'package:mini_inventory_system/features/products/data/datasources/product_local_data_source.dart';
import 'package:mini_inventory_system/features/products/data/models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {

  ProductRepositoryImpl(this.localDataSource);
  final ProductLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    try {
      final result = await localDataSource.getProducts();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> addProduct(Product product) async {
    try {
      // ✅ استخدام fromEntity
      final model = ProductModel.fromEntity(product);
      final result = await localDataSource.addProduct(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> updateProduct(Product product) async {
    try {
      // ✅ استخدام fromEntity
      final model = ProductModel.fromEntity(product);
      final result = await localDataSource.updateProduct(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(int id) async {
    try {
      await localDataSource.deleteProduct(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      final result = await localDataSource.searchProducts(query);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> filterProductsByCategory(
    int categoryId,
  ) async {
    try {
      final result = await localDataSource.filterProductsByCategory(categoryId);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchAndFilterProducts({
    required String query,
    int? categoryId,
  }) async {
    try {
      final result = await localDataSource.searchAndFilterProducts(
        query: query,
        categoryId: categoryId,
      );
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
