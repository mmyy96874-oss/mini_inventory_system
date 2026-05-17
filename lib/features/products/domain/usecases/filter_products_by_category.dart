import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/repositories/product_repository.dart';

// ✅ Type = List<Product>
class FilterProductsByCategory implements UseCase<List<Product>, int> {

  FilterProductsByCategory(this.repository);
  final ProductRepository repository;

  @override
  Future<Either<Failure, List<Product>>> call(int params) async {
    return await repository.filterProductsByCategory(params);
  }
}
