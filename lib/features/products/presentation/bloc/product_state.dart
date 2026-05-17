import 'package:equatable/equatable.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();

  @override
  List<Object?> get props => [];
}

class ProductLoading extends ProductState {
  const ProductLoading();

  @override
  List<Object?> get props => [];
}

class ProductLoaded extends ProductState {

  const ProductLoaded({required this.products, required this.filteredProducts});
  final List<Product> products;
  final List<Product> filteredProducts;

  @override
  List<Object?> get props => [products, filteredProducts];
}

class ProductError extends ProductState {

  const ProductError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
