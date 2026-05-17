import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/repositories/product_repository.dart';

class SearchAndFilterProductsParams {

  const SearchAndFilterProductsParams({required this.query, this.categoryId});
  final String query;
  final int? categoryId;
}

class SearchAndFilterProducts
    implements UseCase<List<Product>, SearchAndFilterProductsParams> {

  SearchAndFilterProducts(this.repository);
  final ProductRepository repository;

  @override
  Future<Either<Failure, List<Product>>> call(
    SearchAndFilterProductsParams params,
  ) async {
    return await repository.searchAndFilterProducts(
      query: params.query,
      categoryId: params.categoryId,
    );
  }
}
