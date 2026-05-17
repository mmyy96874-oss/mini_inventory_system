import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';
import 'package:mini_inventory_system/features/customers/domain/repositories/customer_repository.dart';

// ✅ Type = List<Customer>
class GetCustomers implements UseCase<List<Customer>, NoParams> {

  GetCustomers(this.repository);
  final CustomerRepository repository;

  @override
  Future<Either<Failure, List<Customer>>> call(NoParams params) async {
    return await repository.getCustomers();
  }
}
