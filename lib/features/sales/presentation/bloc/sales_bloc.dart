import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sale.dart';
import 'package:mini_inventory_system/features/sales/presentation/bloc/sales_event.dart';
import 'package:mini_inventory_system/features/sales/presentation/bloc/sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {

  SalesBloc({required this.createSale}) : super(const SalesInitial()) {
    on<CreateSaleEvent>(_onCreateSale);
  }
  final CreateSale createSale;

  Future<void> _onCreateSale(
    CreateSaleEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(const SalesLoading());

    final result = await createSale(
      CreateSaleParams(sale: event.sale, items: event.items),
    );

    result.fold(
      (failure) => emit(SalesError(_mapFailureToMessage(failure))),
      (_) => emit(const SalesSuccess('تم حفظ الفاتورة وخصم المخزون بنجاح')),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    return switch (failure) {
      ValidationFailure(:final message) => message,
      StockFailure(:final message) => message,
      DatabaseFailure(:final message) => message,
      NotFoundFailure(:final message) => message,
      CreditLimitFailure(:final message) => message,
      InsufficientStockFailure(:final message) => message,
      _ => 'حدث خطأ غير متوقع',
    };
  }
}
