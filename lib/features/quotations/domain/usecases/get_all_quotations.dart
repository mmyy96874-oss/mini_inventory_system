import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/quotations/domain/repositories/quotation_repository.dart';

// ✅ يرث من UseCase
class GetAllQuotations
    implements UseCase<List<Map<String, dynamic>>, NoParams> {

  GetAllQuotations(this.repository);
  final QuotationRepository repository;

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> call(
    NoParams params,
  ) async {
    return await repository.getAllQuotations();
  }
}
