import '../../../../core/database/database_helper.dart';
import '../models/purchase_invoice_model.dart';

abstract class PurchaseLocalDataSource {
  Future<void> createPurchase({
    required PurchaseInvoiceModel invoice,
    required List<Map<String, dynamic>> items,
  });
  Future<List<Map<String, dynamic>>> getAllPurchases();
}

class PurchaseLocalDataSourceImpl implements PurchaseLocalDataSource {
  final DatabaseHelper dbHelper;

  PurchaseLocalDataSourceImpl(this.dbHelper);

  @override
  Future<void> createPurchase({
    required PurchaseInvoiceModel invoice,
    required List<Map<String, dynamic>> items,
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      final purchaseId = await txn.insert('purchases', invoice.toMap());

      for (final item in items) {
        await txn.insert('purchase_items', {
          'purchase_id': purchaseId,
          'product_id': item['product_id'],
          'quantity': item['quantity'],
          'unit_price': item['unit_price'],
          'subtotal': item['subtotal'],
        });

        // ✅ زيادة المخزون
        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity + ? WHERE id = ?',
          [item['quantity'], item['product_id']],
        );

        // ✅ إضافة لحركة المخزون
        final remaining = (await txn.query('products', where: 'id = ?', whereArgs: [item['product_id']])).first['quantity'];
        await txn.insert('stock_movements', {
          'product_id': item['product_id'],
          'type': 'PURCHASE',
          'quantity': item['quantity'],
          'date': DateTime.now().toIso8601String(),
          'remaining_quantity': remaining,
        });
      }

      // ✅ تحديث رصيد المورد إذا آجل
      if (invoice.isCredit && invoice.supplierId != null) {
        await txn.rawUpdate(
          'UPDATE suppliers SET balance = balance + ? WHERE id = ?',
          [invoice.totalAmount, invoice.supplierId],
        );
      }
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getAllPurchases() async {
    final db = await dbHelper.database;
    return await db.query('purchases', orderBy: 'id DESC');
  }
}