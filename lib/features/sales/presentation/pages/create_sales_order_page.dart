import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/get_customers.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sales_order_item.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sales_order.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_list_item.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';

class CreateSalesOrderPage extends StatefulWidget {
  const CreateSalesOrderPage({super.key});
  @override
  State<CreateSalesOrderPage> createState() => _CreateSalesOrderPageState();
}

class _CreateSalesOrderPageState extends State<CreateSalesOrderPage> {
  List<Customer> customers = [];
  List<Product> products = [];
  Customer? selectedCustomer;
  Product? selectedProduct;
  final quantityController = TextEditingController(text: '1');
  final List<SalesOrderItem> items = [];
  late String orderNumber;
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() { super.initState(); orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}'; _load(); }
  @override
  void dispose() { quantityController.dispose(); super.dispose(); }

  Future<void> _load() async {
    final c = await sl<GetCustomers>()(NoParams());
    final p = await sl<GetProducts>()(NoParams());
    c.fold((_) => customers = [], (d) => customers = d);
    p.fold((_) => products = [], (d) => products = d);
    if (mounted) setState(() => isLoading = false);
  }

  double get total => items.fold(0, (s, i) => s + i.subtotal);

  void _add() {
    if (selectedProduct == null) { _msg('اختر المنتج'); return; }
    final q = int.tryParse(quantityController.text.trim()) ?? 0;
    if (q <= 0) { _msg('كمية غير صحيحة'); return; }
    final p = selectedProduct!;
    if (q > p.availableQuantity) { _msg('الكمية أكبر من المتوفر'); return; }
    setState(() { items.add(SalesOrderItem(orderId: 0, productId: p.id!, quantity: q, unitPrice: p.salePrice, subtotal: p.salePrice * q)); selectedProduct = null; quantityController.text = '1'; });
  }

  Future<void> _save() async {
    if (selectedCustomer == null) { _msg('اختر العميل'); return; }
    if (items.isEmpty) { _msg('أضف منتجات'); return; }
    setState(() => isSaving = true);
    final r = await sl<CreateSalesOrder>()(CreateSalesOrderParams(order: SalesOrder(orderNumber: orderNumber, customerName: selectedCustomer!.name, orderDate: DateTime.now().toIso8601String(), totalAmount: total, status: 'OPEN'), items: items));
    if (!mounted) return;
    r.fold((f) { setState(() => isSaving = false); _msg(f is StockFailure || f is ValidationFailure ? f.message : 'فشل الإنشاء'); }, (_) {
      setState(() { isSaving = false; items.clear(); selectedCustomer = null; selectedProduct = null; orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}'; });
      _msg('تم الحجز بنجاح');
    });
  }

  void _msg(String m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m))); }
  Product? _find(int id) => products.cast<Product?>().firstWhere((p) => p?.id == id, orElse: () => null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageWrapper(
      title: 'أمر بيع',
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFFF8C42).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), child: Column(children: [ // ✅
            Text(orderNumber, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFFFF8C42))),
            Text('الإجمالي: ${total.toStringAsFixed(2)} ريال', style: const TextStyle(color: Color(0xFFFF8C42), fontSize: 16)),
          ])),
          const SizedBox(height: 16),
          DropdownButtonFormField<Customer>(initialValue: selectedCustomer, isExpanded: true, decoration: InputDecoration(labelText: 'اختر العميل', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), items: customers.map((e) => DropdownMenuItem(value: e, child: Text('${e.name} | السقف: ${e.creditLimit} | المتبقي: ${e.remainingCredit.toStringAsFixed(0)}', overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => selectedCustomer = v)),
          const SizedBox(height: 12),
          DropdownButtonFormField<Product>(initialValue: selectedProduct, isExpanded: true, decoration: InputDecoration(labelText: 'اختر المنتج', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), items: products.map((e) => DropdownMenuItem(value: e, child: Text('${e.name} | المتاح: ${e.availableQuantity} | السعر: ${e.salePrice}', overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => selectedProduct = v)),
          const SizedBox(height: 12),
          TextField(controller: quantityController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'الكمية', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor)),
          const SizedBox(height: 12),
          ElevatedButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded), label: const Text('إضافة المنتج'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF8C42), padding: const EdgeInsets.symmetric(vertical: 14))),
          const SizedBox(height: 16),
          if (items.isEmpty) const EmptyState(icon: Icons.assignment_rounded, title: 'لا توجد منتجات', subtitle: 'أضف منتجات لأمر البيع')
          else ...items.asMap().entries.map((e) { final i = e.value; final p = _find(i.productId); return AppListItem(title: p?.name ?? 'منتج', subtitle: 'الكمية: ${i.quantity} | السعر: ${i.unitPrice} | الإجمالي: ${i.subtotal.toStringAsFixed(2)}', icon: Icons.inventory_2_rounded, color: 0xFFFF8C42, trailingWidget: IconButton(icon: const Icon(Icons.delete_rounded, color: Colors.red), onPressed: () => setState(() => items.removeAt(e.key)))); }),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFFF8C42).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), child: Text('الإجمالي: ${total.toStringAsFixed(2)} ريال', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFFFF8C42)))), // ✅
          const SizedBox(height: 16),
          ElevatedButton(onPressed: isSaving ? null : _save, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF8C42), padding: const EdgeInsets.symmetric(vertical: 14)), child: isSaving ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('حفظ أمر البيع', style: TextStyle(fontSize: 16))),
        ]),
      ),
    );
  }
}