import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_repository.dart';

// ✅ يرث من UseCase
class GetDashboardSummary implements UseCase<Map<String, dynamic>, NoParams> {

  GetDashboardSummary(this.repository);
  final SalesRepository repository;

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(NoParams params) async {
    return await repository.getDashboardSummary();
  }
}
