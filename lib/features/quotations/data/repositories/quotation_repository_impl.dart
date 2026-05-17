import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation_item.dart';
import 'package:mini_inventory_system/features/quotations/domain/repositories/quotation_repository.dart';
import 'package:mini_inventory_system/features/quotations/data/datasources/quotation_local_data_source.dart';
import 'package:mini_inventory_system/features/quotations/data/models/quotation_item_model.dart';
import 'package:mini_inventory_system/features/quotations/data/models/quotation_model.dart';

class QuotationRepositoryImpl implements QuotationRepository {

  QuotationRepositoryImpl(this.localDataSource);
  final QuotationLocalDataSource localDataSource;

  @override
  Future<Either<Failure, void>> createQuotation({
    required Quotation quotation,
    required List<QuotationItem> items,
  }) async {
    try {
      // ✅ استخدام fromEntity
      final quotationModel = QuotationModel.fromEntity(quotation);

      final itemModels = items
          .map((item) => QuotationItemModel.fromEntity(item))
          .toList();

      await localDataSource.createQuotation(
        quotation: quotationModel,
        items: itemModels,
      );

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllQuotations() async {
    try {
      final result = await localDataSource.getAllQuotations();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getQuotationItems(
    int quotationId,
  ) async {
    try {
      final result = await localDataSource.getQuotationItems(quotationId);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
