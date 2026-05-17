import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/purchase_repository.dart';

class CreatePurchaseParams {
  final Map<String, dynamic> invoice;
  final List<Map<String, dynamic>> items;

  const CreatePurchaseParams({required this.invoice, required this.items});
}

class CreatePurchase implements UseCase<void, CreatePurchaseParams> {
  final PurchaseRepository repository;
  CreatePurchase(this.repository);

  @override
  Future<Either<Failure, void>> call(CreatePurchaseParams params) async {
    if (params.items.isEmpty) {
      return const Left(ValidationFailure('يجب إضافة منتج واحد على الأقل'));
    }
    return await repository.createPurchase(invoice: params.invoice, items: params.items);
  }
}