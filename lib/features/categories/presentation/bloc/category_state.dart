import 'package:equatable/equatable.dart';
import 'package:mini_inventory_system/features/categories/domain/entities/category.dart';

abstract class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {

  const CategoryLoaded(this.categories);
  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}

class CategoryError extends CategoryState {

  const CategoryError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
