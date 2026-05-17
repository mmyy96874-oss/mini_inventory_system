import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/add_customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/delete_customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/get_customers.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/update_customer.dart';
import 'package:mini_inventory_system/features/customers/presentation/bloc/customer_event.dart';
import 'package:mini_inventory_system/features/customers/presentation/bloc/customer_state.dart';

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {

  CustomerBloc({
    required this.getCustomers,
    required this.addCustomer,
    required this.updateCustomer,
    required this.deleteCustomer,
  }) : super(CustomerInitial()) {
    on<GetCustomersEvent>(_onGetCustomers);
    on<AddCustomerEvent>(_onAddCustomer);
    on<UpdateCustomerEvent>(_onUpdateCustomer);
    on<DeleteCustomerEvent>(_onDeleteCustomer);
  }
  final GetCustomers getCustomers;
  final AddCustomer addCustomer;
  final UpdateCustomer updateCustomer;
  final DeleteCustomer deleteCustomer;

  Future<void> _onGetCustomers(
    GetCustomersEvent event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerLoading());

    final result = await getCustomers(NoParams());

    result.fold(
      (failure) => emit(CustomerError(_mapFailureToMessage(failure))),
      (data) => emit(CustomerLoaded(data)),
    );
  }

  Future<void> _onAddCustomer(
    AddCustomerEvent event,
    Emitter<CustomerState> emit,
  ) async {
    final result = await addCustomer(event.customer);

    result.fold(
      (failure) => emit(CustomerError(_mapFailureToMessage(failure))),
      (_) => add(GetCustomersEvent()),
    );
  }

  Future<void> _onUpdateCustomer(
    UpdateCustomerEvent event,
    Emitter<CustomerState> emit,
  ) async {
    final result = await updateCustomer(event.customer);

    result.fold(
      (failure) => emit(CustomerError(_mapFailureToMessage(failure))),
      (_) => add(GetCustomersEvent()),
    );
  }

  Future<void> _onDeleteCustomer(
    DeleteCustomerEvent event,
    Emitter<CustomerState> emit,
  ) async {
    final result = await deleteCustomer(event.id);

    result.fold(
      (failure) => emit(CustomerError(_mapFailureToMessage(failure))),
      (_) => add(GetCustomersEvent()),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is DatabaseFailure) return failure.message;
    if (failure is ValidationFailure) return failure.message;
    return 'حدث خطأ غير متوقع';
  }
}
