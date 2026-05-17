import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/supplier.dart';
import '../repositories/supplier_repository.dart';

// ✅ الكلاس اسمه GetSuppliers
class GetSuppliers implements UseCase<List<Supplier>, NoParams> {
  final SupplierRepository repository;
  GetSuppliers(this.repository);

  @override
  Future<Either<Failure, List<Supplier>>> call(NoParams params) async {
    return await repository.getSuppliers();
  }
}