import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';
import 'package:mini_inventory_system/features/categories/domain/repositories/category_repository.dart';

// ✅ Type = List<Category>
class GetCategories implements UseCase<List<Category>, NoParams> {

  GetCategories(this.repository);
  final CategoryRepository repository;

  @override
  Future<Either<Failure, List<Category>>> call(NoParams params) async {
    return await repository.getCategories();
  }
}
