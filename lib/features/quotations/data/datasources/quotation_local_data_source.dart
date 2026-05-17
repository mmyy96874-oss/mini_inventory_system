import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/features/quotations/data/models/quotation_item_model.dart';
import 'package:mini_inventory_system/features/quotations/data/models/quotation_model.dart';

abstract class QuotationLocalDataSource {
  Future<int> createQuotation({
    required QuotationModel quotation,
    required List<QuotationItemModel> items,
  });

  Future<List<Map<String, dynamic>>> getAllQuotations();

  Future<List<Map<String, dynamic>>> getQuotationItems(int quotationId);
}

class QuotationLocalDataSourceImpl implements QuotationLocalDataSource {

  QuotationLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<int> createQuotation({
    required QuotationModel quotation,
    required List<QuotationItemModel> items,
  }) async {
    final db = await dbHelper.database;
    int quotationId = 0;

    await db.transaction((txn) async {
      quotationId = await txn.insert('quotations', quotation.toMap());

      for (final item in items) {
        await txn.insert('quotation_items', {
          'quotation_id': quotationId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'subtotal': item.subtotal,
        });
      }
    });

    return quotationId;
  }

  @override
  Future<List<Map<String, dynamic>>> getAllQuotations() async {
    final db = await dbHelper.database;

    return await db.query('quotations', orderBy: 'id DESC');
  }

  @override
  Future<List<Map<String, dynamic>>> getQuotationItems(int quotationId) async {
    final db = await dbHelper.database;

    return await db.rawQuery(
      '''
      SELECT 
        quotation_items.id,
        quotation_items.quotation_id,
        quotation_items.product_id,
        products.name AS product_name,
        quotation_items.quantity,
        quotation_items.unit_price,
        quotation_items.subtotal
      FROM quotation_items
      INNER JOIN products ON products.id = quotation_items.product_id
      WHERE quotation_items.quotation_id = ?
    ''',
      [quotationId],
    );
  }
}
