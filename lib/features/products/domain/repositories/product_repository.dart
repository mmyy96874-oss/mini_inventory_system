import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> addProduct(Product product);
  Future<Either<Failure, Product>> updateProduct(Product product);
  Future<Either<Failure, void>> deleteProduct(int id);

  Future<Either<Failure, List<Product>>> searchProducts(String query);
  Future<Either<Failure, List<Product>>> filterProductsByCategory(
    int categoryId,
  );
  Future<Either<Failure, List<Product>>> searchAndFilterProducts({
    required String query,
    int? categoryId,
  });
}
