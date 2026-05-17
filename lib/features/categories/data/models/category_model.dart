import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';

class CategoryModel extends Category {

  factory CategoryModel.fromEntity(Category category) {
    return CategoryModel(
      id: category.id,
      name: category.name,
      description: category.description,
    );
  }
  const CategoryModel({super.id, required super.name, super.description});

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {if (id != null) 'id': id, 'name': name, 'description': description};
  }
}
