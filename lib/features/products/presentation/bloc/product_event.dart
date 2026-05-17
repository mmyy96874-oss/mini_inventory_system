import 'package:equatable/equatable.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class GetProductsEvent extends ProductEvent {
  const GetProductsEvent();

  @override
  List<Object?> get props => [];
}

class AddProductEvent extends ProductEvent {

  const AddProductEvent(this.product);
  final Product product;

  @override
  List<Object?> get props => [product];
}

class UpdateProductEvent extends ProductEvent {

  const UpdateProductEvent(this.product);
  final Product product;

  @override
  List<Object?> get props => [product];
}

class DeleteProductEvent extends ProductEvent {

  const DeleteProductEvent(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}

class SearchProductEvent extends ProductEvent {

  const SearchProductEvent(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class FilterByCategoryEvent extends ProductEvent {

  const FilterByCategoryEvent(this.categoryId);
  final int categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class ClearProductFilterEvent extends ProductEvent {
  const ClearProductFilterEvent();

  @override
  List<Object?> get props => [];
}
