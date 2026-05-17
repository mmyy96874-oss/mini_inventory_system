import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validators.dart';
import '../entities/supplier.dart';
import '../repositories/supplier_repository.dart';

class AddSupplier implements UseCase<Supplier, Supplier> {
  final SupplierRepository repository;
  AddSupplier(this.repository);

  @override
  Future<Either<Failure, Supplier>> call(Supplier params) async {
    if (!Validators.isTextValid(params.name)) {
      return const Left(ValidationFailure('اسم المورد مطلوب'));
    }
    if (!Validators.isTextValid(params.phone)) {
      return const Left(ValidationFailure('رقم الجوال مطلوب'));
    }
    return await repository.addSupplier(params);
  }
}