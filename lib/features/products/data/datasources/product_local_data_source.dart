import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/features/products/data/models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> addStockBatch({
    required int productId,
    required int quantity,
    required double costPrice,
  });

  Future<void> addOpeningStock({
    required int productId,
    required int quantity,
    required double costPrice,
  });

  Future<List<ProductModel>> getProducts();
  Future<ProductModel> addProduct(ProductModel product);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<void> deleteProduct(int id);

  Future<List<ProductModel>> searchProducts(String query);
  Future<List<ProductModel>> filterProductsByCategory(int categoryId);
  Future<List<ProductModel>> searchAndFilterProducts({
    required String query,
    int? categoryId,
  });

  Future<void> updateAverageCost({
    required int productId,
    required int newQuantity,
    required double purchasePrice,
  });
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {

  ProductLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<void> addStockBatch({
    required int productId,
    required int quantity,
    required double costPrice,
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      await txn.insert('stock_batches', {
        'product_id': productId,
        'quantity': quantity,
        'remaining_quantity': quantity,
        'cost_price': costPrice,
        'created_at': DateTime.now().toIso8601String(),
      });

      await txn.rawUpdate(
        '''
        UPDATE products
        SET quantity = quantity + ?
        WHERE id = ?
        ''',
        [quantity, productId],
      );
    });
  }

  @override
  Future<void> addOpeningStock({
    required int productId,
    required int quantity,
    required double costPrice,
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      await txn.insert('stock_batches', {
        'product_id': productId,
        'quantity': quantity,
        'remaining_quantity': quantity,
        'cost_price': costPrice,
        'created_at': DateTime.now().toIso8601String(),
      });

      await txn.rawUpdate(
        '''
        UPDATE products
        SET quantity = quantity + ?
        WHERE id = ?
        ''',
        [quantity, productId],
      );

      await txn.insert('stock_movements', {
        'product_id': productId,
        'type': 'OPENING',
        'quantity': quantity,
        'date': DateTime.now().toIso8601String(),
        'remaining_quantity': quantity,
      });
    });
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    final db = await dbHelper.database;
    final result = await db.query('products', orderBy: 'id DESC');
    return result.map((e) => ProductModel.fromMap(e)).toList();
  }

  @override
  Future<ProductModel> addProduct(ProductModel product) async {
    final db = await dbHelper.database;
    final id = await db.insert('products', product.toMap());

    // ✅ إرجاع البيانات من قاعدة البيانات
    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);
    return ProductModel.fromMap(result.first);
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    final db = await dbHelper.database;

    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );

    // ✅ إرجاع البيانات المحدثة
    final result = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [product.id],
    );
    return ProductModel.fromMap(result.first);
  }

  @override
  Future<void> deleteProduct(int id) async {
    final db = await dbHelper.database;

    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'products',
      where: 'name LIKE ? OR sku LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'id DESC',
    );

    return result.map((e) => ProductModel.fromMap(e)).toList();
  }

  @override
  Future<List<ProductModel>> filterProductsByCategory(int categoryId) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'products',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'id DESC',
    );

    return result.map((e) => ProductModel.fromMap(e)).toList();
  }

  @override
  Future<List<ProductModel>> searchAndFilterProducts({
    required String query,
    int? categoryId,
  }) async {
    final db = await dbHelper.database;

    if (query.trim().isEmpty && categoryId == null) {
      return getProducts();
    }

    if (query.trim().isNotEmpty && categoryId != null) {
      final result = await db.query(
        'products',
        where: '(name LIKE ? OR sku LIKE ?) AND category_id = ?',
        whereArgs: ['%$query%', '%$query%', categoryId],
        orderBy: 'id DESC',
      );

      return result.map((e) => ProductModel.fromMap(e)).toList();
    }

    if (query.trim().isNotEmpty) {
      return searchProducts(query);
    }

    return filterProductsByCategory(categoryId!);
  }

  @override
  Future<void> updateAverageCost({
    required int productId,
    required int newQuantity,
    required double purchasePrice,
  }) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );

    if (result.isEmpty) return;

    final oldQty = result.first['quantity'] as int;
    final oldAvg = (result.first['average_cost'] as num).toDouble();

    final totalCost = (oldQty * oldAvg) + (newQuantity * purchasePrice);
    final totalQty = oldQty + newQuantity;

    if (totalQty <= 0) return;

    final newAvg = totalCost / totalQty;

    await db.update(
      'products',
      {'average_cost': newAvg, 'quantity': totalQty},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }
}
