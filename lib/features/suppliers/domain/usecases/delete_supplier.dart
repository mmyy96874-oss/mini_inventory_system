import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/supplier_repository.dart';

class DeleteSupplier implements UseCase<void, int> {
  final SupplierRepository repository;
  DeleteSupplier(this.repository);

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (params <= 0) {
      return const Left(ValidationFailure('معرف المورد غير صالح'));
    }
    return await repository.deleteSupplier(params);
  }
}