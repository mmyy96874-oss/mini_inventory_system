import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/usecases/get_products.dart';
import '../../../suppliers/domain/entities/supplier.dart';
import '../../../suppliers/domain/usecases/get_suppliers.dart';
import '../../domain/usecases/create_purchase.dart';
import '../../../../features/shared/widgets/page_wrapper.dart';
import '../../../../features/shared/widgets/app_list_item.dart';
import '../../../../features/shared/widgets/empty_state.dart';

class CreatePurchasePage extends StatefulWidget {
  const CreatePurchasePage({super.key});
  @override
  State<CreatePurchasePage> createState() => _CreatePurchasePageState();
}

class _CreatePurchasePageState extends State<CreatePurchasePage> {
  List<Product> products = [];
  List<Supplier> suppliers = [];
  Product? selectedProduct;
  Supplier? selectedSupplier;
  String paymentType = 'CASH';
  final qtyC = TextEditingController(text: '1');
  final List<Map<String, dynamic>> items = [];
  late String invoiceNumber;

  @override
  void initState() {
    super.initState();
    invoiceNumber = 'PUR-${DateTime.now().millisecondsSinceEpoch}';
    _load();
  }

  Future<void> _load() async {
    final p = await sl<GetProducts>()(NoParams());
    final s = await sl<GetSuppliers>()(NoParams());
    p.fold((_) {}, (d) => products = d);
    s.fold((_) {}, (d) => suppliers = d);
    if (mounted) setState(() {});
  }

  double get total => items.fold(0, (s, i) => s + (i['subtotal'] as double));

  void _addItem() {
    if (selectedProduct == null) return;
    final q = int.tryParse(qtyC.text) ?? 0;
    if (q <= 0) return;
    final p = selectedProduct!;
    setState(() {
      items.add({'product_id': p.id, 'product_name': p.name, 'quantity': q, 'unit_price': p.purchasePrice, 'subtotal': p.purchasePrice * q});
      qtyC.text = '1';
      selectedProduct = null;
    });
  }

  Future<void> _save() async {
    if (items.isEmpty) return;
    final result = await sl<CreatePurchase>()(CreatePurchaseParams(
      invoice: {
        'invoice_number': invoiceNumber,
        'supplier_id': selectedSupplier?.id,
        'supplier_name': selectedSupplier?.name,
        'purchase_date': DateTime.now().toIso8601String(),
        'total_amount': total,
        'payment_type': paymentType,
      },
      items: items,
    ));

    result.fold(
          (f) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.toString()))),
          (_) {
        setState(() { items.clear(); selectedSupplier = null; invoiceNumber = 'PUR-${DateTime.now().millisecondsSinceEpoch}'; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ فاتورة الشراء')));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageWrapper(
      title: 'فاتورة شراء',
      child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF00CEC9).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), child: Text(invoiceNumber, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF00CEC9)))),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: paymentType,
          decoration: InputDecoration(labelText: 'نوع الفاتورة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor),
          items: const [DropdownMenuItem(value: 'CASH', child: Text('💵 نقدي')), DropdownMenuItem(value: 'CREDIT', child: Text('📋 آجل'))],
          onChanged: (v) => setState(() => paymentType = v!),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<Supplier>(
          initialValue: selectedSupplier,
          decoration: InputDecoration(labelText: 'اختر المورد', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor),
          items: suppliers.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
          onChanged: (v) => setState(() => selectedSupplier = v),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<Product>(
          initialValue: selectedProduct,
          decoration: InputDecoration(labelText: 'اختر المنتج', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor),
          items: products.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} | التكلفة: ${p.purchasePrice}'))).toList(),
          onChanged: (v) => setState(() => selectedProduct = v),
        ),
        const SizedBox(height: 12),
        TextField(controller: qtyC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'الكمية', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: theme.cardColor)),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: _addItem, icon: const Icon(Icons.add_rounded), label: const Text('إضافة المنتج'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00CEC9), padding: const EdgeInsets.symmetric(vertical: 14))),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const EmptyState(icon: Icons.shopping_cart_rounded, title: 'لا توجد منتجات', subtitle: 'أضف منتجات للفاتورة')
        else ...items.asMap().entries.map((e) {
          return AppListItem(title: e.value['product_name'] ?? '', subtitle: 'الكمية: ${e.value['quantity']} | السعر: ${e.value['unit_price']} | الإجمالي: ${(e.value['subtotal'] as double).toStringAsFixed(2)}', icon: Icons.inventory_2_rounded, color: 0xFF00CEC9, trailingWidget: IconButton(icon: const Icon(Icons.delete_rounded, color: Colors.red), onPressed: () => setState(() => items.removeAt(e.key))));
        }),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF00CEC9).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)), child: Text('الإجمالي: ${total.toStringAsFixed(2)} ريال', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFF00CEC9)))),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _save, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00CEC9), padding: const EdgeInsets.symmetric(vertical: 14)), child: const Text('حفظ فاتورة الشراء', style: TextStyle(fontSize: 16))),
      ])),
    );
  }
}