import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mini_inventory_system/features/categories/presentation/bloc/category_event.dart';
import 'package:mini_inventory_system/features/categories/presentation/bloc/category_state.dart';

import 'package:mini_inventory_system/features/categories/domain/usecases/get_categories.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/add_category.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/update_category.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/delete_category.dart';

import 'package:mini_inventory_system/core/usecases/usecase.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {

  CategoryBloc({
    required this.getCategories,
    required this.addCategory,
    required this.updateCategory,
    required this.deleteCategory,
  }) : super(CategoryInitial()) {
    on<GetCategoriesEvent>(_onGetCategories);
    on<AddCategoryEvent>(_onAddCategory);
    on<UpdateCategoryEvent>(_onUpdateCategory);
    on<DeleteCategoryEvent>(_onDeleteCategory);
  }
  final GetCategories getCategories;
  final AddCategory addCategory;
  final UpdateCategory updateCategory;
  final DeleteCategory deleteCategory;

  Future<void> _onGetCategories(
    GetCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(CategoryLoading());

    final result = await getCategories(NoParams());

    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (data) => emit(CategoryLoaded(data)),
    );
  }

  Future<void> _onAddCategory(
    AddCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final result = await addCategory(event.category);

    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (_) => add(const GetCategoriesEvent()),
    );
  }

  Future<void> _onUpdateCategory(
    UpdateCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final result = await updateCategory(event.category);

    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (_) => add(const GetCategoriesEvent()),
    );
  }

  Future<void> _onDeleteCategory(
    DeleteCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    final result = await deleteCategory(event.id);

    result.fold(
      (failure) => emit(CategoryError(failure.toString())),
      (_) => add(const GetCategoriesEvent()),
    );
  }
}
