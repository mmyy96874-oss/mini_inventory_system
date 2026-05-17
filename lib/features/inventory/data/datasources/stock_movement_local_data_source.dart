import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/features/inventory/data/models/stock_movement_model.dart';

abstract class StockMovementLocalDataSource {
  Future<List<StockMovementModel>> getMovementsByProduct(int productId);
  Future<void> addMovement(StockMovementModel movement);
}

class StockMovementLocalDataSourceImpl implements StockMovementLocalDataSource {

  StockMovementLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<List<StockMovementModel>> getMovementsByProduct(int productId) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'stock_movements',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'id DESC',
    );

    return result.map((e) => StockMovementModel.fromMap(e)).toList();
  }

  @override
  Future<void> addMovement(StockMovementModel movement) async {
    final db = await dbHelper.database;

    await db.insert('stock_movements', movement.toMap());
  }
}
