import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/get_customers.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation.dart';
import 'package:mini_inventory_system/features/quotations/domain/entities/quotation_item.dart';
import 'package:mini_inventory_system/features/quotations/domain/usecases/create_quotation.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_list_item.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';

class CreateQuotationPage extends StatefulWidget {
  const CreateQuotationPage({super.key});
  @override
  State<CreateQuotationPage> createState() => _CreateQuotationPageState();
}

class _CreateQuotationPageState extends State<CreateQuotationPage> {
  List<Customer> customers = [];
  List<Product> products = [];
  Customer? selectedCustomer;
  Product? selectedProduct;
  final quantityController = TextEditingController(text: '1');
  final List<QuotationItem> items = [];
  late String quotationNumber;
  bool isSaving = false;

  @override
  void initState() { super.initState(); quotationNumber = 'QUO-${DateTime.now().millisecondsSinceEpoch}'; _load(); }
  @override
  void dispose() { quantityController.dispose(); super.dispose(); }

  Future<void> _load() async {
    final a = await sl<GetCustomers>()(NoParams());
    final b = await sl<GetProducts>()(NoParams());
    a.fold((_) {}, (d) => customers = d);
    b.fold((_) {}, (d) => products = d);
    if (mounted) setState(() {});
  }

  double get total => items.fold(0, (s, i) => s + i.subtotal);

  void _add() {
    if (selectedProduct == null) { _msg('اختر المنتج'); return; }
    final q = int.tryParse(quantityController.text.trim()) ?? 0;
    if (q <= 0) { _msg('كمية غير صالحة'); return; }
    final p = selectedProduct!;
    final idx = items.indexWhere((i) => i.productId == p.id);
    setState(() {
      if (idx != -1) { final o = items[idx]; items[idx] = QuotationItem(quotationId: 0, productId: o.productId, quantity: o.quantity + q, unitPrice: o.unitPrice, subtotal: o.unitPrice * (o.quantity + q)); }
      else { items.add(QuotationItem(quotationId: 0, productId: p.id!, quantity: q, unitPrice: p.salePrice, subtotal: p.salePrice * q)); }
      selectedProduct = null; quantityController.text = '1';
    });
  }

  Future<void> _save() async {
    if (selectedCustomer == null) { _msg('اختر العميل'); return; }
    if (items.isEmpty) { _msg('أضف منتجات'); return; }
    setState(() => isSaving = true);
    final r = await sl<CreateQuotation>()(CreateQuotationParams(quotation: Quotation(quotationNumber: quotationNumber, customerName: selectedCustomer!.name, quotationDate: DateTime.now().toIso8601String(), totalAmount: total, status: 'DRAFT'), items: items));
    if (!mounted) return;
    r.fold((_) { setState(() => isSaving = false); _msg('حدث خطأ'); }, (_) {
      setState(() { isSaving = false; items.clear(); selectedCustomer = null; selectedProduct = null; quantityController.text = '1'; quotationNumber = 'QUO-${DateTime.now().millisecondsSinceEpoch}'; });
      _msg('تم حفظ عرض السعر بنجاح');
    });
  }

  void _msg(String m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m))); }
  Product? _find(int id) => products.cast<Product?>().firstWhere((p) => p?.id == id, orElse: () => null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageWrapper(
      title: 'عرض سعر',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF9B59FF).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), // ✅
            child: Column(children: [
              Text(quotationNumber, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFF9B59FF))),
              Text('الإجمالي: ${total.toStringAsFixed(2)} ريال', style: const TextStyle(color: Color(0xFF9B59FF), fontSize: 16)),
            ]),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<Customer>(initialValue: selectedCustomer, isExpanded: true, decoration: InputDecoration(labelText: 'اختر العميل', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), items: customers.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(), onChanged: (v) => setState(() => selectedCustomer = v)),
          const SizedBox(height: 12),
          DropdownButtonFormField<Product>(initialValue: selectedProduct, isExpanded: true, decoration: InputDecoration(labelText: 'اختر المنتج', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), items: products.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} | السعر: ${p.salePrice}', overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => selectedProduct = v)),
          const SizedBox(height: 12),
          TextField(controller: quantityController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'الكمية', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor)),
          const SizedBox(height: 12),
          ElevatedButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded), label: const Text('إضافة المنتج'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9B59FF), padding: const EdgeInsets.symmetric(vertical: 14))),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const EmptyState(icon: Icons.request_quote_rounded, title: 'لا توجد منتجات', subtitle: 'أضف منتجات لعرض السعر')
          else ...items.asMap().entries.map((e) { final i = e.value; final p = _find(i.productId); return AppListItem(title: p?.name ?? 'منتج', subtitle: 'الكمية: ${i.quantity} | السعر: ${i.unitPrice} | الإجمالي: ${i.subtotal.toStringAsFixed(2)}', icon: Icons.inventory_2_rounded, color: 0xFF9B59FF, trailingWidget: IconButton(icon: const Icon(Icons.delete_rounded, color: Colors.red), onPressed: () => setState(() => items.removeAt(e.key)))); }),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF9B59FF).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), // ✅
            child: Text('الإجمالي: ${total.toStringAsFixed(2)} ريال', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFF9B59FF))),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: isSaving ? null : _save, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9B59FF), padding: const EdgeInsets.symmetric(vertical: 14)), child: isSaving ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('حفظ عرض السعر', style: TextStyle(fontSize: 16))),
        ]),
      ),
    );
  }
}