import 'package:sqflite/sqflite.dart';

import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/data/models/sale_item_model.dart';
import 'package:mini_inventory_system/features/sales/data/models/sale_model.dart';

abstract class SalesLocalDataSource {
  Future<List<Map<String, dynamic>>> getSaleItems(int saleId);
  Future<Map<String, dynamic>> getDashboardSummary();
  Future<List<Map<String, dynamic>>> getTopProducts();
  Future<void> createSaleFromQuotation(int quotationId);
  Future<void> createSale({
    required SaleModel sale,
    required List<SaleItemModel> items,
  });
  Future<List<Map<String, dynamic>>> getAllSales();
  Future<void> createSaleFromOrder(int orderId);
}

class SalesLocalDataSourceImpl implements SalesLocalDataSource {

  SalesLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<List<Map<String, dynamic>>> getSaleItems(int saleId) async {
    final db = await dbHelper.database;

    return await db.rawQuery(
      '''
      SELECT 
        sale_items.id,
        sale_items.sale_id,
        sale_items.product_id,
        products.name AS product_name,
        sale_items.quantity,
        sale_items.unit_price,
        sale_items.cost_price,
        sale_items.subtotal,
        sale_items.profit
      FROM sale_items
      INNER JOIN products ON products.id = sale_items.product_id
      WHERE sale_items.sale_id = ?
    ''',
      [saleId],
    );
  }

  // ================= FIFO =================
  Future<double> _consumeFifoCost({
    required DatabaseExecutor txn,
    required int productId,
    required int quantity,
  }) async {
    int remainingToSell = quantity;
    double totalCost = 0;

    final batches = await txn.query(
      'stock_batches',
      where: 'product_id = ? AND remaining_quantity > 0',
      whereArgs: [productId],
      orderBy: 'created_at ASC',
    );

    for (final batch in batches) {
      if (remainingToSell <= 0) break;

      final batchId = batch['id'] as int;
      final batchRemaining = batch['remaining_quantity'] as int;
      final costPrice = (batch['cost_price'] as num).toDouble();

      final takeQty = remainingToSell > batchRemaining
          ? batchRemaining
          : remainingToSell;

      totalCost += takeQty * costPrice;

      await txn.update(
        'stock_batches',
        {'remaining_quantity': batchRemaining - takeQty},
        where: 'id = ?',
        whereArgs: [batchId],
      );

      remainingToSell -= takeQty;
    }

    if (remainingToSell > 0) {
      throw const StockFailure('دفعات FIFO غير كافية لهذا المنتج');
    }

    return totalCost;
  }

  // ================= CREATE SALE =================
  @override
  Future<void> createSale({
    required SaleModel sale,
    required List<SaleItemModel> items,
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      // تحقق المخزون
      for (final item in items) {
        final productRows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [item.productId],
          limit: 1,
        );

        if (productRows.isEmpty) {
          throw const StockFailure('المنتج غير موجود');
        }

        final currentQuantity = productRows.first['quantity'] as int;

        if (currentQuantity < item.quantity) {
          throw const StockFailure('الكمية غير كافية');
        }
      }

      // ✅ فحص سقف الدين وتحديث رصيد العميل (للآجل فقط + للعملاء المسجلين فقط)
      if (sale.isCredit &&
          sale.customerName != null &&
          sale.customerName!.isNotEmpty) {
        final customerRows = await txn.query(
          'customers',
          where: 'LOWER(name) = LOWER(?)',
          whereArgs: [sale.customerName],
          limit: 1,
        );

        if (customerRows.isNotEmpty) {
          // العميل موجود في قاعدة البيانات
          final customer = customerRows.first;
          final creditLimit = (customer['credit_limit'] as num).toDouble();
          final currentBalance =
              (customer['current_balance'] as num?)?.toDouble() ?? 0.0;

          // فحص سقف الدين
          if (currentBalance + sale.totalAmount > creditLimit) {
            throw CreditLimitFailure(
              'تجاوز سقف الدين للعميل: ${sale.customerName}. المتبقي: ${(creditLimit - currentBalance).toStringAsFixed(2)}',
            );
          }

          // تحديث رصيد العميل (للآجل فقط)
          await txn.rawUpdate(
            'UPDATE customers SET current_balance = current_balance + ? WHERE LOWER(name) = LOWER(?)',
            [sale.totalAmount, sale.customerName],
          );
        }
        // ✅ لو العميل مش موجود في القاعدة → ما يفحص وما يحدث رصيد (عميل جديد مؤقت)
      }
      // ✅ لو نقدي → ما يفحص وما يحدث رصيد أبداً

      final saleId = await txn.insert('sales', sale.toMap());

      for (final item in items) {
        final product = (await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [item.productId],
          limit: 1,
        )).first;

        final settingsResult = await txn.query(
          'settings',
          where: 'key = ?',
          whereArgs: ['valuation_method'],
          limit: 1,
        );

        final valuationMethod = settingsResult.isNotEmpty
            ? settingsResult.first['value'] as String
            : 'WEIGHTED_AVERAGE';

        double totalCost;

        if (valuationMethod == 'FIFO') {
          totalCost = await _consumeFifoCost(
            txn: txn,
            productId: item.productId,
            quantity: item.quantity,
          );
        } else {
          final avg = (product['average_cost'] as num?)?.toDouble() ?? 0.0;
          final purchase = (product['purchase_price'] as num).toDouble();

          totalCost = (avg > 0 ? avg : purchase) * item.quantity;
        }

        final costPrice = totalCost / item.quantity;
        final profit = item.subtotal - totalCost;

        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'cost_price': costPrice,
          'subtotal': item.subtotal,
          'profit': profit,
        });

        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity - ? WHERE id = ?',
          [item.quantity, item.productId],
        );

        final remaining = (await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [item.productId],
        )).first['quantity'];

        await txn.insert('stock_movements', {
          'product_id': item.productId,
          'type': 'SALE',
          'quantity': item.quantity,
          'date': DateTime.now().toIso8601String(),
          'remaining_quantity': remaining,
        });
      }
    });
  }

  // ================= ORDER =================
  @override
  Future<void> createSaleFromOrder(int orderId) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      final order = (await txn.query(
        'sales_orders',
        where: 'id = ?',
        whereArgs: [orderId],
      )).first;

      if (order['status'] == 'INVOICED') {
        throw const ValidationFailure('تم التحويل مسبقًا');
      }

      final items = await txn.query(
        'sales_order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );

      final saleId = await txn.insert('sales', {
        'invoice_number': 'INV-${DateTime.now().millisecondsSinceEpoch}',
        'customer_name': order['customer_name'],
        'sale_date': DateTime.now().toIso8601String(),
        'total_amount': order['total_amount'],
        'payment_type': 'CREDIT', // أمر البيع دايماً آجل
      });

      for (final item in items) {
        final qty = item['quantity'] as int;
        final productId = item['product_id'] as int;

        final totalCost = await _consumeFifoCost(
          txn: txn,
          productId: productId,
          quantity: qty,
        );

        final costPrice = totalCost / qty;
        final subtotal = (item['subtotal'] as num).toDouble();

        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': productId,
          'quantity': qty,
          'unit_price': item['unit_price'],
          'cost_price': costPrice,
          'subtotal': subtotal,
          'profit': subtotal - totalCost,
        });

        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity - ?, reserved_quantity = reserved_quantity - ? WHERE id = ?',
          [qty, qty, productId],
        );
      }

      await txn.update(
        'sales_orders',
        {'status': 'INVOICED'},
        where: 'id = ?',
        whereArgs: [orderId],
      );
    });
  }

  // ================= QUOTATION =================
  @override
  Future<void> createSaleFromQuotation(int quotationId) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      final quotation = (await txn.query(
        'quotations',
        where: 'id = ?',
        whereArgs: [quotationId],
      )).first;

      if (quotation['status'] == 'INVOICED') {
        throw const ValidationFailure('تم التحويل مسبقًا');
      }

      final items = await txn.query(
        'quotation_items',
        where: 'quotation_id = ?',
        whereArgs: [quotationId],
      );

      final saleId = await txn.insert('sales', {
        'invoice_number': 'INV-${DateTime.now().millisecondsSinceEpoch}',
        'customer_name': quotation['customer_name'],
        'sale_date': DateTime.now().toIso8601String(),
        'total_amount': quotation['total_amount'],
        'payment_type': 'CREDIT', // عرض السعر المحول دايماً آجل
      });

      for (final item in items) {
        final qty = item['quantity'] as int;
        final productId = item['product_id'] as int;

        final totalCost = await _consumeFifoCost(
          txn: txn,
          productId: productId,
          quantity: qty,
        );

        final subtotal = (item['subtotal'] as num).toDouble();

        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': productId,
          'quantity': qty,
          'unit_price': item['unit_price'],
          'cost_price': totalCost / qty,
          'subtotal': subtotal,
          'profit': subtotal - totalCost,
        });

        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity - ? WHERE id = ?',
          [qty, productId],
        );
      }

      await txn.update(
        'quotations',
        {'status': 'INVOICED'},
        where: 'id = ?',
        whereArgs: [quotationId],
      );
    });
  }

  // ================= DASHBOARD =================
  @override
  Future<Map<String, dynamic>> getDashboardSummary() async {
    final db = await dbHelper.database;

    final sales = await db.rawQuery(
      'SELECT COALESCE(SUM(total_amount),0) AS total_sales FROM sales',
    );

    final profit = await db.rawQuery(
      'SELECT COALESCE(SUM(profit),0) AS total_profit FROM sale_items',
    );

    final invoices = await db.rawQuery(
      'SELECT COUNT(*) AS invoice_count FROM sales',
    );

    final lowStock = await db.rawQuery(
      'SELECT COUNT(*) AS low_stock_count FROM products WHERE quantity <= min_stock',
    );

    return {
      'total_sales': sales.first['total_sales'],
      'total_profit': profit.first['total_profit'],
      'invoice_count': invoices.first['invoice_count'],
      'low_stock_count': lowStock.first['low_stock_count'],
    };
  }

  // ================= TOP PRODUCTS =================
  @override
  Future<List<Map<String, dynamic>>> getTopProducts() async {
    final db = await dbHelper.database;

    final result = await db.rawQuery('''
      SELECT 
        products.name AS product_name,
        SUM(sale_items.quantity) AS total_quantity,
        SUM(sale_items.subtotal) AS total_sales
      FROM sale_items
      INNER JOIN products ON products.id = sale_items.product_id
      GROUP BY sale_items.product_id
      ORDER BY total_quantity DESC
      LIMIT 10
    ''');

    final totalSales = await db.rawQuery(
      'SELECT COALESCE(SUM(subtotal),0) AS total FROM sale_items',
    );

    final grandTotal = (totalSales.first['total'] as num).toDouble();

    return result.map((e) {
      final sales = (e['total_sales'] as num).toDouble();

      return {
        'product_name': e['product_name'],
        'total_quantity': e['total_quantity'],
        'total_sales': sales,
        'percentage': grandTotal > 0 ? (sales / grandTotal) * 100 : 0,
      };
    }).toList();
  }

  // ================= ALL SALES =================
  @override
  Future<List<Map<String, dynamic>>> getAllSales() async {
    final db = await dbHelper.database;
    return await db.query('sales', orderBy: 'id DESC');
  }
}
