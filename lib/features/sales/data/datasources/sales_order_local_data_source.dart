import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/data/models/sales_order_item_model.dart';
import 'package:mini_inventory_system/features/sales/data/models/sales_order_model.dart';

abstract class SalesOrderLocalDataSource {
  Future<List<Map<String, dynamic>>> getAllOrders();
  Future<void> createOrder({
    required SalesOrderModel order,
    required List<SalesOrderItemModel> items,
  });
}

class SalesOrderLocalDataSourceImpl implements SalesOrderLocalDataSource {

  SalesOrderLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await dbHelper.database;
    return await db.query('sales_orders', orderBy: 'id DESC');
  }

  @override
  Future<void> createOrder({
    required SalesOrderModel order,
    required List<SalesOrderItemModel> items,
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      // 1. التحقق من سقف ائتمان العميل قبل البدء (Business Logic)
      final customerRows = await txn.query(
        'customers',
        where: 'name = ?', // ملاحظة: يفضل استخدام ID مستقبلاً لضمان الدقة
        whereArgs: [order.customerName],
        limit: 1,
      );

      if (customerRows.isNotEmpty) {
        final customer = customerRows.first;
        final double creditLimit = (customer['credit_limit'] as num).toDouble();
        final double currentBalance = (customer['current_balance'] as num)
            .toDouble();

        // منع الحجز إذا كان إجمالي المديونية سيتجاوز الحد المسموح[cite: 1]
        if (currentBalance + order.totalAmount > creditLimit) {
          throw ValidationFailure(
            'تجاوز سقف الائتمان للعميل: ${order.customerName}. المتبقي المتاح: ${creditLimit - currentBalance}',
          );
        }
      }

      // 2. التحقق من توفر الكميات في المخزن (Inventory Validation)
      for (final item in items) {
        final productRows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [item.productId],
          limit: 1,
        );

        if (productRows.isEmpty) {
          throw StockFailure('المنتج ذو الرقم ${item.productId} غير موجود');
        }

        final int quantity = productRows.first['quantity'] as int;
        final int reservedQuantity =
            productRows.first['reserved_quantity'] as int;
        final int availableQuantity = quantity - reservedQuantity;

        if (item.quantity > availableQuantity) {
          throw StockFailure(
            'الكمية غير متاحة للمنتج: ${productRows.first['name']}. المتوفر فعلياً: $availableQuantity',
          );
        }
      }

      // 3. إدخال رأس أمر البيع (Header)
      final orderId = await txn.insert('sales_orders', order.toMap());

      // 4. إدخال تفاصيل الأصناف وتحديث المحجوز (Lines & Reservation)[cite: 3]
      for (final item in items) {
        await txn.insert('sales_order_items', {
          'order_id': orderId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'subtotal': item.subtotal,
        });

        // حجز الكمية لضمان عدم بيعها من فاتورة أخرى أثناء انتظار هذا الطلب[cite: 3]
        await txn.rawUpdate(
          '''
          UPDATE products
          SET reserved_quantity = reserved_quantity + ?
          WHERE id = ?
          ''',
          [item.quantity, item.productId],
        );
      }

      // 5. تحديث مديونية العميل (إذا كان الطلب سيؤثر على الحساب مباشرة)[cite: 1]
      // ملاحظة: عادة يتم التحديث المالي عند تحويل الطلب لفاتورة،
      // ولكن وضعه هنا يضمن حجز "القيمة المالية" من سقف الائتمان فوراً.
      if (customerRows.isNotEmpty) {
        await txn.rawUpdate(
          '''
          UPDATE customers
          SET current_balance = current_balance + ?
          WHERE name = ?
          ''',
          [order.totalAmount, order.customerName],
        );
      }
    });
  }
}
