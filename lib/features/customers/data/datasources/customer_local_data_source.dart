import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/features/customers/data/models/customer_model.dart';

abstract class CustomerLocalDataSource {
  Future<List<CustomerModel>> getCustomers();
  Future<CustomerModel> addCustomer(CustomerModel customer);
  Future<CustomerModel> updateCustomer(CustomerModel customer);
  Future<void> deleteCustomer(int id);
}

class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {

  CustomerLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<List<CustomerModel>> getCustomers() async {
    final db = await dbHelper.database;
    final result = await db.query('customers', orderBy: 'id DESC');
    return result.map((e) => CustomerModel.fromMap(e)).toList();
  }

  @override
  Future<CustomerModel> addCustomer(CustomerModel customer) async {
    final db = await dbHelper.database;
    final id = await db.insert('customers', customer.toMap());

    // ✅ إرجاع العميل مع id والبيانات كاملة
    final result = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
    return CustomerModel.fromMap(result.first);
  }

  @override
  Future<CustomerModel> updateCustomer(CustomerModel customer) async {
    final db = await dbHelper.database;

    await db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );

    // ✅ إرجاع العميل بعد التحديث من قاعدة البيانات
    final result = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customer.id],
    );
    return CustomerModel.fromMap(result.first);
  }

  @override
  Future<void> deleteCustomer(int id) async {
    final db = await dbHelper.database;

    await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }
}
