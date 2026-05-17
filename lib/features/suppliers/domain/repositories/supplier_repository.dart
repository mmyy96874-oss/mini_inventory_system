import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/supplier.dart';

abstract class SupplierRepository {
  Future<Either<Failure, List<Supplier>>> getSuppliers();
  Future<Either<Failure, Supplier>> addSupplier(Supplier supplier);
  Future<Either<Failure, Supplier>> updateSupplier(Supplier supplier);
  Future<Either<Failure, void>> deleteSupplier(int id);
}