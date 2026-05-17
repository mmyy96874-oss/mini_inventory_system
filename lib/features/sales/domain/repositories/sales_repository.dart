import 'package:dartz/dartz.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale_item.dart';

abstract class SalesRepository {
  Future<Either<Failure, Map<String, dynamic>>> getDashboardSummary();
  Future<Either<Failure, void>> createSale({
    required Sale sale,
    required List<SaleItem> items,
  });
  Future<Either<Failure, void>> createSaleFromQuotation(int quotationId);
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllSales();

  Future<Either<Failure, List<Map<String, dynamic>>>> getSaleItems(int saleId);

  // 🔥 تحويل Sales Order إلى فاتورة
  Future<Either<Failure, void>> createSaleFromOrder(int orderId);
}
