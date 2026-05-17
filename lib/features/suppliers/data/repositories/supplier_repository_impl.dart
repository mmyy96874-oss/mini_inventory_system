import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/supplier_repository.dart';
import '../datasources/supplier_local_data_source.dart';
import '../models/supplier_model.dart';

class SupplierRepositoryImpl implements SupplierRepository {
  final SupplierLocalDataSource localDataSource;

  SupplierRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Supplier>>> getSuppliers() async {
    try {
      final result = await localDataSource.getSuppliers();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Supplier>> addSupplier(Supplier supplier) async {
    try {
      final model = SupplierModel.fromEntity(supplier);
      final result = await localDataSource.addSupplier(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Supplier>> updateSupplier(Supplier supplier) async {
    try {
      final model = SupplierModel.fromEntity(supplier);
      final result = await localDataSource.updateSupplier(model);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSupplier(int id) async {
    try {
      await localDataSource.deleteSupplier(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}