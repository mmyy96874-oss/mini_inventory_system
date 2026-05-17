import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/customers/domain/entities/customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/get_customers.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale_item.dart';
import 'package:mini_inventory_system/features/sales/presentation/bloc/sales_bloc.dart';
import 'package:mini_inventory_system/features/sales/presentation/bloc/sales_event.dart';
import 'package:mini_inventory_system/features/sales/presentation/bloc/sales_state.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_list_item.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';

class CreateSalePage extends StatefulWidget {
  const CreateSalePage({super.key});
  @override
  State<CreateSalePage> createState() => _CreateSalePageState();
}

class _CreateSalePageState extends State<CreateSalePage> {
  List<Product> products = [];
  List<Customer> customers = [];
  Product? selectedProduct;
  Customer? selectedCustomer;
  bool isExistingCustomer = false;
  final customerNameController = TextEditingController();
  String paymentType = 'CASH';
  final quantityController = TextEditingController(text: '1');
  final List<SaleItem> saleItems = [];
  late String invoiceNumber;

  @override
  void initState() { super.initState(); invoiceNumber = 'INV-${DateTime.now().millisecondsSinceEpoch}'; _loadProducts(); _loadCustomers(); }
  @override
  void dispose() { quantityController.dispose(); customerNameController.dispose(); super.dispose(); }

  Future<void> _loadProducts() async { final r = await sl<GetProducts>()(NoParams()); if (mounted) r.fold((_) => setState(() => products = []), (d) => setState(() => products = d)); }
  Future<void> _loadCustomers() async { final r = await sl<GetCustomers>()(NoParams()); if (mounted) r.fold((_) => setState(() => customers = []), (d) => setState(() => customers = d)); }

  double get totalAmount => saleItems.fold(0, (sum, item) => sum + item.subtotal);

  void _addItem() {
    FocusScope.of(context).unfocus();
    if (selectedProduct == null) { _msg('اختر المنتج'); return; }
    final q = int.tryParse(quantityController.text.trim()) ?? 0;
    if (q <= 0) { _msg('كمية غير صالحة'); return; }
    final p = selectedProduct!;
    if (q > p.availableQuantity) { _msg('المخزون غير كافٍ'); return; }
    final idx = saleItems.indexWhere((i) => i.productId == p.id);
    setState(() {
      if (idx != -1) { final o = saleItems[idx]; final nq = o.quantity + q; if (nq > p.availableQuantity) { _msg('المخزون غير كافٍ'); return; } saleItems[idx] = SaleItem(saleId: 0, productId: o.productId, quantity: nq, unitPrice: o.unitPrice, subtotal: o.unitPrice * nq); }
      else { saleItems.add(SaleItem(saleId: 0, productId: p.id!, quantity: q, unitPrice: p.salePrice, subtotal: p.salePrice * q)); }
      quantityController.text = '1'; selectedProduct = null;
    });
  }

  void _saveSale(BuildContext ctx) {
    FocusScope.of(ctx).unfocus();
    final name = customerNameController.text.trim();
    if (name.isEmpty) { _msg('اكتب اسم العميل'); return; }
    if (saleItems.isEmpty) { _msg('أضف منتجًا واحدًا على الأقل'); return; }
    if (paymentType == 'CREDIT' && isExistingCustomer && selectedCustomer != null) {
      final c = selectedCustomer!;
      if (c.currentBalance + totalAmount > c.creditLimit) { _msg('تجاوز سقف الدين: ${c.remainingCredit.toStringAsFixed(2)}'); return; }
    }
    ctx.read<SalesBloc>().add(CreateSaleEvent(sale: Sale(invoiceNumber: invoiceNumber, customerName: name, saleDate: DateTime.now().toIso8601String(), totalAmount: totalAmount, paymentType: paymentType), items: saleItems));
  }

  void _reset() { setState(() { saleItems.clear(); selectedProduct = null; selectedCustomer = null; isExistingCustomer = false; customerNameController.clear(); paymentType = 'CASH'; quantityController.text = '1'; invoiceNumber = 'INV-${DateTime.now().millisecondsSinceEpoch}'; }); _loadProducts(); _loadCustomers(); }
  void _msg(String m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m))); }
  Product? _findProduct(int id) => products.cast<Product?>().firstWhere((p) => p?.id == id, orElse: () => null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider(
      create: (_) => SalesBloc(createSale: sl()),
      child: Builder(builder: (context) {
        return BlocListener<SalesBloc, SalesState>(
          listener: (c, s) { if (s is SalesSuccess) { _msg(s.message); _reset(); } if (s is SalesError) _msg(s.message); },
          child: PageWrapper(
            title: 'فاتورة بيع',
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)), child: Column(children: [ // ✅
                  Text(invoiceNumber, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: theme.colorScheme.primary)),
                  const SizedBox(height: 4),
                  Text('الإجمالي: ${totalAmount.toStringAsFixed(2)} ريال', style: TextStyle(color: theme.colorScheme.primary, fontSize: 16)),
                ])),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(initialValue: paymentType, decoration: InputDecoration(labelText: 'نوع الفاتورة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), items: const [DropdownMenuItem(value: 'CASH', child: Text('💵 نقدي')), DropdownMenuItem(value: 'CREDIT', child: Text('📋 آجل'))], onChanged: (v) => setState(() => paymentType = v!)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(flex: 3, child: TextField(controller: customerNameController, decoration: InputDecoration(labelText: 'اسم العميل', hintText: 'اكتب أو اختر', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor, suffixIcon: isExistingCustomer ? const Icon(Icons.check_circle, color: Colors.green) : null), onChanged: (v) { final f = customers.where((c) => c.name.trim().toLowerCase() == v.trim().toLowerCase()); setState(() { if (f.isNotEmpty) { selectedCustomer = f.first; isExistingCustomer = true; } else { selectedCustomer = null; isExistingCustomer = false; } }); })),
                  const SizedBox(width: 8),
                  Expanded(flex: 1, child: DropdownButtonFormField<Customer>(initialValue: null, isExpanded: true, decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), hint: const Text('📋'), items: customers.map((c) => DropdownMenuItem(value: c, child: Text(c.name, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) { if (v != null) { customerNameController.text = v.name; setState(() { selectedCustomer = v; isExistingCustomer = true; }); } })),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<Product>(initialValue: selectedProduct, isExpanded: true, decoration: InputDecoration(labelText: 'اختر المنتج', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor), items: products.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} | المتاح: ${p.availableQuantity} | السعر: ${p.salePrice}', overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => selectedProduct = v)),
                const SizedBox(height: 12),
                TextField(controller: quantityController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'الكمية', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor)),
                const SizedBox(height: 12),
                ElevatedButton.icon(onPressed: _addItem, icon: const Icon(Icons.add_rounded), label: const Text('إضافة المنتج'), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14))),
                const SizedBox(height: 16),
                if (saleItems.isEmpty) const EmptyState(icon: Icons.receipt_long_rounded, title: 'لا توجد منتجات', subtitle: 'أضف منتجات للفاتورة')
                else ...saleItems.asMap().entries.map((e) { final i = e.value; final p = _findProduct(i.productId); return AppListItem(title: p?.name ?? 'منتج', subtitle: 'الكمية: ${i.quantity} | السعر: ${i.unitPrice} | الإجمالي: ${i.subtotal.toStringAsFixed(2)}', icon: Icons.inventory_2_rounded, color: 0xFF4CAF50, trailingWidget: IconButton(icon: const Icon(Icons.delete_rounded, color: Colors.red), onPressed: () => setState(() => saleItems.removeAt(e.key)))); }),
                const SizedBox(height: 16),
                Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), child: Text('الإجمالي: ${totalAmount.toStringAsFixed(2)} ريال', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: theme.colorScheme.primary))), // ✅
                const SizedBox(height: 16),
                BlocBuilder<SalesBloc, SalesState>(builder: (c, s) => ElevatedButton(onPressed: s is SalesLoading ? null : () => _saveSale(context), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)), child: s is SalesLoading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('حفظ الفاتورة', style: TextStyle(fontSize: 16)))),
              ]),
            ),
          ),
        );
      }),
    );
  }
}