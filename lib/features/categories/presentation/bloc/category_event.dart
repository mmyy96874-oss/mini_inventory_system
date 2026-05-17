import 'package:equatable/equatable.dart';
import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class GetCategoriesEvent extends CategoryEvent {
  const GetCategoriesEvent(); // ✅ أضف هذا السطر

  @override
  List<Object?> get props => []; // ✅ أضف props
}

class AddCategoryEvent extends CategoryEvent {

  const AddCategoryEvent(this.category);
  final Category category;

  @override
  List<Object?> get props => [category];
}

class UpdateCategoryEvent extends CategoryEvent {

  const UpdateCategoryEvent(this.category);
  final Category category;

  @override
  List<Object?> get props => [category];
}

class DeleteCategoryEvent extends CategoryEvent {

  const DeleteCategoryEvent(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}
