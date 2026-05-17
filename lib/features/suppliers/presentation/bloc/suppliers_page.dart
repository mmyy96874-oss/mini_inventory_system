import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/supplier.dart';
import '../bloc/supplier_bloc.dart';
import '../bloc/supplier_event.dart';
import '../bloc/supplier_state.dart';
import '../../../../features/shared/widgets/page_wrapper.dart';
import '../../../../features/shared/widgets/app_list_item.dart';
import '../../../../features/shared/widgets/empty_state.dart';
import '../../../../features/shared/widgets/app_shimmer.dart';
import '../../../../features/shared/widgets/error_state.dart';

class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupplierBloc(
        getSuppliers: sl(),
        addSupplier: sl(),
        updateSupplier: sl(),
        deleteSupplier: sl(),
      )..add(const GetSuppliersEvent()),
      child: Builder(builder: (context) {
        return PageWrapper(
          title: 'الموردين',
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color(0xFF6C5CE7),
            onPressed: () => _showDialog(context),
            child: const Icon(Icons.add_rounded),
          ),
          child: BlocBuilder<SupplierBloc, SupplierState>(
            builder: (context, state) {
              if (state is SupplierLoading) {
                return ListView(padding: const EdgeInsets.all(16), children: List.generate(5, (i) => const Padding(padding: EdgeInsets.only(bottom: 8), child: AppShimmer(height: 72, radius: 16))));
              }
              if (state is SupplierError) {
                return ErrorState(message: state.message, onRetry: () => context.read<SupplierBloc>().add(const GetSuppliersEvent()));
              }
              if (state is SupplierLoaded) {
                if (state.suppliers.isEmpty) {
                  return EmptyState(icon: Icons.business_rounded, title: 'لا يوجد موردين', subtitle: 'اضغط على زر الإضافة', buttonText: 'إضافة مورد', onButtonPressed: () => _showDialog(context));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16), itemCount: state.suppliers.length,
                  itemBuilder: (c, i) {
                    final s = state.suppliers[i];
                    return AppListItem(
                      title: s.name,
                      subtitle: '📱 ${s.phone} | 💰 الرصيد: ${s.balance.toStringAsFixed(0)}',
                      icon: Icons.business_rounded,
                      color: 0xFF6C5CE7,
                      trailing: s.balance.toStringAsFixed(0),
                      trailingWidget: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(icon: Icon(Icons.edit_rounded, color: Colors.blue.shade400, size: 20), onPressed: () => _showDialog(context, supplier: s)),
                        IconButton(icon: Icon(Icons.delete_rounded, color: Colors.red.shade400, size: 20), onPressed: () {
                          context.read<SupplierBloc>().add(DeleteSupplierEvent(s.id!));
                        }),
                      ]),
                    );
                  },
                );
              }
              return const SizedBox();
            },
          ),
        );
      }),
    );
  }

  void _showDialog(BuildContext context, {Supplier? supplier}) {
    final nameC = TextEditingController(text: supplier?.name ?? '');
    final phoneC = TextEditingController(text: supplier?.phone ?? '');
    final addressC = TextEditingController(text: supplier?.address ?? '');
    final emailC = TextEditingController(text: supplier?.email ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(supplier == null ? 'إضافة مورد' : 'تعديل مورد', textAlign: TextAlign.center),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameC, decoration: InputDecoration(labelText: 'اسم المورد', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: phoneC, decoration: InputDecoration(labelText: 'رقم الجوال', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: addressC, decoration: InputDecoration(labelText: 'العنوان (اختياري)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: emailC, decoration: InputDecoration(labelText: 'الإيميل (اختياري)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () {
            final s = Supplier(id: supplier?.id, name: nameC.text.trim(), phone: phoneC.text.trim(), address: addressC.text.trim().isEmpty ? null : addressC.text.trim(), email: emailC.text.trim().isEmpty ? null : emailC.text.trim());
            context.read<SupplierBloc>().add(supplier == null ? AddSupplierEvent(s) : UpdateSupplierEvent(s));
            Navigator.pop(context);
          }, child: Text(supplier == null ? 'إضافة' : 'حفظ')),
        ],
      ),
    );
  }
}