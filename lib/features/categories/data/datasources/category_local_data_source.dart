import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/features/categories/data/models/category_model.dart';

abstract class CategoryLocalDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel> addCategory(CategoryModel category);
  Future<CategoryModel> updateCategory(CategoryModel category);
  Future<void> deleteCategory(int id);
}

class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {

  CategoryLocalDataSourceImpl(this.dbHelper);
  final DatabaseHelper dbHelper;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final db = await dbHelper.database;
    final result = await db.query('categories', orderBy: 'id DESC');
    return result.map((e) => CategoryModel.fromMap(e)).toList();
  }

  @override
  Future<CategoryModel> addCategory(CategoryModel category) async {
    final db = await dbHelper.database;
    final id = await db.insert('categories', category.toMap());

    // ✅ إرجاع البيانات من قاعدة البيانات
    final result = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    return CategoryModel.fromMap(result.first);
  }

  @override
  Future<CategoryModel> updateCategory(CategoryModel category) async {
    final db = await dbHelper.database;

    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );

    // ✅ إرجاع البيانات المحدثة
    final result = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [category.id],
    );
    return CategoryModel.fromMap(result.first);
  }

  @override
  Future<void> deleteCategory(int id) async {
    final db = await dbHelper.database;

    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
