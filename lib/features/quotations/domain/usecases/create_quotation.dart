import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation_item.dart';
import 'package:mini_inventory_system/features/quotations/domain/repositories/quotation_repository.dart';

class CreateQuotationParams {

  const CreateQuotationParams({required this.quotation, required this.items});
  final Quotation quotation;
  final List<QuotationItem> items;
}

// ✅ يرث من UseCase
class CreateQuotation implements UseCase<void, CreateQuotationParams> {

  CreateQuotation(this.repository);
  final QuotationRepository repository;

  @override
  Future<Either<Failure, void>> call(CreateQuotationParams params) async {
    if (params.items.isEmpty) {
      return const Left(
        ValidationFailure('يجب إضافة منتج واحد على الأقل لعرض السعر'),
      );
    }

    if (params.quotation.totalAmount <= 0) {
      return const Left(ValidationFailure('إجمالي عرض السعر غير صالح'));
    }

    return await repository.createQuotation(
      quotation: params.quotation,
      items: params.items,
    );
  }
}
