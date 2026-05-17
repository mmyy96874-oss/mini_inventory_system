import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/core/utils/validators.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';
import 'package:mini_inventory_system/features/customers/domain/repositories/customer_repository.dart';

// ✅ Type = Customer
class UpdateCustomer implements UseCase<Customer, Customer> {

  UpdateCustomer(this.repository);
  final CustomerRepository repository;

  @override
  Future<Either<Failure, Customer>> call(Customer params) async {
    if (params.id == null) {
      return const Left(ValidationFailure('معرف العميل مطلوب للتعديل'));
    }

    if (!Validators.isTextValid(params.name)) {
      return const Left(ValidationFailure('اسم العميل مطلوب'));
    }

    if (!Validators.isPhoneValid(params.phone)) {
      return const Left(ValidationFailure('رقم الجوال مطلوب'));
    }

    if (!Validators.isCreditLimitValid(params.creditLimit)) {
      return const Left(ValidationFailure('سقف الدين غير صالح'));
    }

    return await repository.updateCustomer(params);
  }
}
