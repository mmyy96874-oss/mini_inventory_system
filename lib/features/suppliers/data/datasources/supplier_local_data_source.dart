import '../../../../core/database/database_helper.dart';
import '../models/supplier_model.dart';

abstract class SupplierLocalDataSource {
  Future<List<SupplierModel>> getSuppliers();
  Future<SupplierModel> addSupplier(SupplierModel supplier);
  Future<SupplierModel> updateSupplier(SupplierModel supplier);
  Future<void> deleteSupplier(int id);
}

class SupplierLocalDataSourceImpl implements SupplierLocalDataSource {
  final DatabaseHelper dbHelper;

  SupplierLocalDataSourceImpl(this.dbHelper);

  @override
  Future<List<SupplierModel>> getSuppliers() async {
    final db = await dbHelper.database;
    final result = await db.query('suppliers', orderBy: 'id DESC');
    return result.map((e) => SupplierModel.fromMap(e)).toList();
  }

  @override
  Future<SupplierModel> addSupplier(SupplierModel supplier) async {
    final db = await dbHelper.database;
    final id = await db.insert('suppliers', supplier.toMap());
    final result = await db.query('suppliers', where: 'id = ?', whereArgs: [id]);
    return SupplierModel.fromMap(result.first);
  }

  @override
  Future<SupplierModel> updateSupplier(SupplierModel supplier) async {
    final db = await dbHelper.database;
    await db.update('suppliers', supplier.toMap(), where: 'id = ?', whereArgs: [supplier.id]);
    final result = await db.query('suppliers', where: 'id = ?', whereArgs: [supplier.id]);
    return SupplierModel.fromMap(result.first);
  }

  @override
  Future<void> deleteSupplier(int id) async {
    final db = await dbHelper.database;
    await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }
}