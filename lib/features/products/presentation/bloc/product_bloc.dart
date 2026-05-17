import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/add_product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/delete_product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/filter_products_by_category.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/search_and_filter_products.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/search_products.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/update_product.dart';
import 'package:mini_inventory_system/features/products/presentation/bloc/product_event.dart';
import 'package:mini_inventory_system/features/products/presentation/bloc/product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {

  ProductBloc({
    required this.getProducts,
    required this.addProduct,
    required this.updateProduct,
    required this.deleteProduct,
    required this.searchProducts,
    required this.filterProductsByCategory,
    required this.searchAndFilterProducts,
  }) : super(const ProductInitial()) {
    on<GetProductsEvent>(_onGetProducts);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<SearchProductEvent>(_onSearchProduct);
    on<FilterByCategoryEvent>(_onFilterByCategory);
    on<ClearProductFilterEvent>(_onClearProductFilter);
  }
  final GetProducts getProducts;
  final AddProduct addProduct;
  final UpdateProduct updateProduct;
  final DeleteProduct deleteProduct;
  final SearchProducts searchProducts;
  final FilterProductsByCategory filterProductsByCategory;
  final SearchAndFilterProducts searchAndFilterProducts;

  String currentQuery = '';
  int? currentCategoryId;

  Future<void> _onGetProducts(
    GetProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    final result = await getProducts(NoParams());

    result.fold(
      (failure) => emit(ProductError(_mapFailureToMessage(failure))),
      (data) => emit(ProductLoaded(products: data, filteredProducts: data)),
    );
  }

  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    final result = await addProduct(event.product);

    result.fold(
      (failure) => emit(ProductError(_mapFailureToMessage(failure))),
      (_) => add(const GetProductsEvent()),
    );
  }

  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    final result = await updateProduct(event.product);

    result.fold(
      (failure) => emit(ProductError(_mapFailureToMessage(failure))),
      (_) => add(const GetProductsEvent()),
    );
  }

  Future<void> _onDeleteProduct(
    DeleteProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    final result = await deleteProduct(event.id);

    result.fold(
      (failure) => emit(ProductError(_mapFailureToMessage(failure))),
      (_) => add(const GetProductsEvent()),
    );
  }

  Future<void> _onSearchProduct(
    SearchProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    currentQuery = event.query;

    emit(const ProductLoading());

    final result = await searchAndFilterProducts(
      SearchAndFilterProductsParams(
        query: currentQuery,
        categoryId: currentCategoryId,
      ),
    );

    result.fold(
      (failure) => emit(ProductError(_mapFailureToMessage(failure))),
      (data) => emit(ProductLoaded(products: data, filteredProducts: data)),
    );
  }

  Future<void> _onFilterByCategory(
    FilterByCategoryEvent event,
    Emitter<ProductState> emit,
  ) async {
    currentCategoryId = event.categoryId;

    emit(const ProductLoading());

    final result = await searchAndFilterProducts(
      SearchAndFilterProductsParams(
        query: currentQuery,
        categoryId: currentCategoryId,
      ),
    );

    result.fold(
      (failure) => emit(ProductError(_mapFailureToMessage(failure))),
      (data) => emit(ProductLoaded(products: data, filteredProducts: data)),
    );
  }

  Future<void> _onClearProductFilter(
    ClearProductFilterEvent event,
    Emitter<ProductState> emit,
  ) async {
    currentQuery = '';
    currentCategoryId = null;
    add(const GetProductsEvent());
  }

  String _mapFailureToMessage(Failure failure) {
    return switch (failure) {
      DatabaseFailure(:final message) => message,
      ValidationFailure(:final message) => message,
      NotFoundFailure(:final message) => message,
      StockFailure(:final message) => message,
      CreditLimitFailure(:final message) => message,
      InsufficientStockFailure(:final message) => message,
      _ => 'حدث خطأ غير متوقع',
    };
  }
}
