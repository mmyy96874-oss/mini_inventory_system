import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation_item.dart';

abstract class QuotationRepository {
  Future<Either<Failure, void>> createQuotation({
    required Quotation quotation,
    required List<QuotationItem> items,
  });

  Future<Either<Failure, List<Map<String, dynamic>>>> getAllQuotations();

  Future<Either<Failure, List<Map<String, dynamic>>>> getQuotationItems(
    int quotationId,
  );
}
