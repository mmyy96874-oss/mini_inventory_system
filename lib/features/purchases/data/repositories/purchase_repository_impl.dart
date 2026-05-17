import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/repositories/purchase_repository.dart';
import '../datasources/purchase_local_data_source.dart';
import '../models/purchase_invoice_model.dart';

class PurchaseRepositoryImpl implements PurchaseRepository {
  final PurchaseLocalDataSource localDataSource;

  PurchaseRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, void>> createPurchase({
    required Map<String, dynamic> invoice,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final model = PurchaseInvoiceModel(
        invoiceNumber: invoice['invoice_number'],
        supplierId: invoice['supplier_id'],
        supplierName: invoice['supplier_name'],
        purchaseDate: invoice['purchase_date'],
        totalAmount: invoice['total_amount'],
        paymentType: invoice['payment_type'] ?? 'CASH',
      );

      await localDataSource.createPurchase(invoice: model, items: items);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllPurchases() async {
    try {
      final result = await localDataSource.getAllPurchases();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}