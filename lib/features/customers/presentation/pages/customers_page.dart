import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/customer.dart';
import '../bloc/customer_bloc.dart';
import '../bloc/customer_event.dart';
import '../bloc/customer_state.dart';
import '../../../../features/shared/widgets/page_wrapper.dart';
import '../../../../features/shared/widgets/app_list_item.dart';
import '../../../../features/shared/widgets/empty_state.dart';
import '../../../../features/shared/widgets/error_state.dart';
import '../../../../features/shared/widgets/app_shimmer.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CustomerBloc(
        getCustomers: sl(),
        addCustomer: sl(),
        updateCustomer: sl(),
        deleteCustomer: sl(),
      )..add(GetCustomersEvent()),
      child: Builder(
        builder: (context) {
          return PageWrapper(
            title: 'إدارة العملاء',
            floatingActionButton: FloatingActionButton(
              onPressed: () => _showDialog(context),
              child: const Icon(Icons.add_rounded),
            ),
            child: BlocBuilder<CustomerBloc, CustomerState>(
              builder: (context, state) {
                if (state is CustomerLoading) {
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: List.generate(5, (i) => const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: AppShimmer(height: 72, radius: 16),
                    )),
                  );
                }

                if (state is CustomerError) {
                  return ErrorState(
                    message: state.message,
                    onRetry: () => context.read<CustomerBloc>().add(GetCustomersEvent()),
                  );
                }

                if (state is CustomerLoaded) {
                  if (state.customers.isEmpty) {
                    return EmptyState(
                      icon: Icons.people_rounded,
                      title: 'لا يوجد عملاء',
                      subtitle: 'اضغط على زر الإضافة لإضافة عميل جديد',
                      buttonText: 'إضافة عميل',
                      onButtonPressed: () => _showDialog(context),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.customers.length,
                    itemBuilder: (context, index) {
                      final customer = state.customers[index];
                      final isOverLimit = customer.isOverCreditLimit;

                      return AppListItem(
                        title: customer.name,
                        subtitle: '📱 ${customer.phone} | 💰 السقف: ${customer.creditLimit.toStringAsFixed(0)} | 📊 الرصيد: ${customer.currentBalance.toStringAsFixed(0)}',
                        icon: Icons.people_rounded,
                        color: isOverLimit ? 0xFFFF4D6A : 0xFF2196F3,
                        trailing: customer.remainingCredit.toStringAsFixed(0),
                        trailingWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isOverLimit)
                              Container(
                                margin: const EdgeInsets.only(right: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF4D6A).withValues(alpha: 0.1), // ✅ تم الإصلاح
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text('⚠️', style: TextStyle(fontSize: 12)),
                              ),
                            IconButton(
                              icon: Icon(Icons.edit_rounded, color: Colors.blue.shade400, size: 20),
                              onPressed: () => _showDialog(context, customer: customer),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_rounded, color: Colors.red.shade400, size: 20),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('حذف العميل', textAlign: TextAlign.center),
                                    content: Text('هل أنت متأكد من حذف "${customer.name}"؟', textAlign: TextAlign.center),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF4D6A)),
                                        onPressed: () {
                                          context.read<CustomerBloc>().add(DeleteCustomerEvent(customer.id!));
                                          Navigator.pop(context);
                                        },
                                        child: const Text('حذف'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          );
        },
      ),
    );
  }

  void _showDialog(BuildContext context, {Customer? customer}) {
    final nameC = TextEditingController(text: customer?.name ?? '');
    final phoneC = TextEditingController(text: customer?.phone ?? '');
    final addressC = TextEditingController(text: customer?.address ?? '');
    final creditC = TextEditingController(text: customer?.creditLimit.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(customer == null ? 'إضافة عميل' : 'تعديل عميل', textAlign: TextAlign.center),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameC, decoration: InputDecoration(labelText: 'اسم العميل', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 12),
            TextField(controller: phoneC, decoration: InputDecoration(labelText: 'رقم الجوال', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 12),
            TextField(controller: addressC, decoration: InputDecoration(labelText: 'العنوان (اختياري)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 12),
            TextField(controller: creditC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'سقف الدين', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final c = Customer(id: customer?.id, name: nameC.text.trim(), phone: phoneC.text.trim(), address: addressC.text.trim().isEmpty ? null : addressC.text.trim(), creditLimit: double.tryParse(creditC.text) ?? 0);
              context.read<CustomerBloc>().add(customer == null ? AddCustomerEvent(c) : UpdateCustomerEvent(c));
              Navigator.pop(context);
            },
            child: Text(customer == null ? 'إضافة' : 'حفظ'),
          ),
        ],
      ),
    );
  }
}