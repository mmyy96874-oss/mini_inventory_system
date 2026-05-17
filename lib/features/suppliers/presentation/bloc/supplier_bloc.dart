import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_suppliers.dart';
import '../../domain/usecases/add_supplier.dart';
import '../../domain/usecases/update_supplier.dart';
import '../../domain/usecases/delete_supplier.dart';
import '../../../../core/usecases/usecase.dart';
import 'supplier_event.dart';
import 'supplier_state.dart';

class SupplierBloc extends Bloc<SupplierEvent, SupplierState> {
  final GetSuppliers getSuppliers;
  final AddSupplier addSupplier;
  final UpdateSupplier updateSupplier;
  final DeleteSupplier deleteSupplier;

  SupplierBloc({
    required this.getSuppliers,
    required this.addSupplier,
    required this.updateSupplier,
    required this.deleteSupplier,
  }) : super(const SupplierInitial()) {
    on<GetSuppliersEvent>(_onGet);
    on<AddSupplierEvent>(_onAdd);
    on<UpdateSupplierEvent>(_onUpdate);
    on<DeleteSupplierEvent>(_onDelete);
  }

  Future<void> _onGet(GetSuppliersEvent e, Emitter<SupplierState> emit) async {
    emit(const SupplierLoading());
    final result = await getSuppliers(NoParams());
    result.fold(
          (f) => emit(SupplierError(f.toString())),
          (d) => emit(SupplierLoaded(d)),
    );
  }

  Future<void> _onAdd(AddSupplierEvent e, Emitter<SupplierState> emit) async {
    final result = await addSupplier(e.supplier);
    result.fold(
          (f) => emit(SupplierError(f.toString())),
          (_) => add(const GetSuppliersEvent()),
    );
  }

  Future<void> _onUpdate(UpdateSupplierEvent e, Emitter<SupplierState> emit) async {
    final result = await updateSupplier(e.supplier);
    result.fold(
          (f) => emit(SupplierError(f.toString())),
          (_) => add(const GetSuppliersEvent()),
    );
  }

  Future<void> _onDelete(DeleteSupplierEvent e, Emitter<SupplierState> emit) async {
    final result = await deleteSupplier(e.id);
    result.fold(
          (f) => emit(SupplierError(f.toString())),
          (_) => add(const GetSuppliersEvent()),
    );
  }
}