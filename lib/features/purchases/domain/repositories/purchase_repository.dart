import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';

abstract class PurchaseRepository {
  Future<Either<Failure, void>> createPurchase({
    required Map<String, dynamic> invoice,
    required List<Map<String, dynamic>> items,
  });
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllPurchases();
}