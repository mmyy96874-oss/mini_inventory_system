import 'package:equatable/equatable.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';

abstract class CustomerState extends Equatable {
  const CustomerState();

  @override
  List<Object?> get props => [];
}

class CustomerInitial extends CustomerState {}

class CustomerLoading extends CustomerState {}

class CustomerLoaded extends CustomerState {

  const CustomerLoaded(this.customers);
  final List<Customer> customers;

  @override
  List<Object?> get props => [customers];
}

class CustomerError extends CustomerState {

  const CustomerError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
