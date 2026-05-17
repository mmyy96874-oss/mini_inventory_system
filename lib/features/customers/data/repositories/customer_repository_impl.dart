import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';
import 'package:mini_inventory_system/features/customers/domain/repositories/customer_repository.dart';
import 'package:mini_inventory_system/features/customers/data/datasources/customer_local_data_source.dart';
import 'package:mini_inventory_system/features/customers/data/models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {

  CustomerRepositoryImpl(this.localDataSource);
  final CustomerLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<Customer>>> getCustomers() async {
    try {
      final result = await localDataSource.getCustomers();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> addCustomer(Customer customer) async {
    try {
      // ✅ استخدام fromEntity بدل إنشاء يدوي
      final model = CustomerModel.fromEntity(customer);

      final result = await localDataSource.addCustomer(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> updateCustomer(Customer customer) async {
    try {
      // ✅ استخدام fromEntity بدل إنشاء يدوي
      final model = CustomerModel.fromEntity(customer);

      final result = await localDataSource.updateCustomer(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCustomer(int id) async {
    try {
      await localDataSource.deleteCustomer(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
