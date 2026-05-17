import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/purchase_repository.dart';

class GetAllPurchases implements UseCase<List<Map<String, dynamic>>, NoParams> {
  final PurchaseRepository repository;
  GetAllPurchases(this.repository);

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> call(NoParams params) async {
    return await repository.getAllPurchases();
  }
}