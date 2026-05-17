import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale_item.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_repository.dart';
import 'package:mini_inventory_system/features/sales/data/datasources/sales_local_data_source.dart';
import 'package:mini_inventory_system/features/sales/data/models/sale_item_model.dart';
import 'package:mini_inventory_system/features/sales/data/models/sale_model.dart';

class SalesRepositoryImpl implements SalesRepository {

  SalesRepositoryImpl(this.localDataSource);
  final SalesLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getSaleItems(
    int saleId,
  ) async {
    try {
      final result = await localDataSource.getSaleItems(saleId);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createSale({
    required Sale sale,
    required List<SaleItem> items,
  }) async {
    try {
      // ✅ استخدام fromEntity
      final saleModel = SaleModel.fromEntity(sale);

      final itemModels = items
          .map((item) => SaleItemModel.fromEntity(item))
          .toList();

      await localDataSource.createSale(sale: saleModel, items: itemModels);

      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllSales() async {
    try {
      final result = await localDataSource.getAllSales();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createSaleFromOrder(int orderId) async {
    try {
      await localDataSource.createSaleFromOrder(orderId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createSaleFromQuotation(int quotationId) async {
    try {
      await localDataSource.createSaleFromQuotation(quotationId);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getDashboardSummary() async {
    try {
      final result = await localDataSource.getDashboardSummary();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
