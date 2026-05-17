import 'package:equatable/equatable.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';

abstract class CustomerEvent extends Equatable {
  const CustomerEvent();

  @override
  List<Object?> get props => [];
}

class GetCustomersEvent extends CustomerEvent {}

class AddCustomerEvent extends CustomerEvent {

  const AddCustomerEvent(this.customer);
  final Customer customer;

  @override
  List<Object?> get props => [customer];
}

class UpdateCustomerEvent extends CustomerEvent {

  const UpdateCustomerEvent(this.customer);
  final Customer customer;

  @override
  List<Object?> get props => [customer];
}

class DeleteCustomerEvent extends CustomerEvent {

  const DeleteCustomerEvent(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}
