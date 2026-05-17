import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/customers/domain/repositories/customer_repository.dart';

// ✅ Type = void
class DeleteCustomer implements UseCase<void, int> {

  DeleteCustomer(this.repository);
  final CustomerRepository repository;

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (params <= 0) {
      return const Left(ValidationFailure('معرف العميل غير صالح'));
    }

    return await repository.deleteCustomer(params);
  }
}
