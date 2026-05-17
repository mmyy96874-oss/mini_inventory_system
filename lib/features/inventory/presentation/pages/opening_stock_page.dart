import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/features/products/data/datasources/product_local_data_source.dart';
import 'package:mini_inventory_system/features/products/data/models/product_model.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';

class OpeningStockPage extends StatefulWidget {
  const OpeningStockPage({super.key});
  @override
  State<OpeningStockPage> createState() => _OpeningStockPageState();
}

class _OpeningStockPageState extends State<OpeningStockPage> {
  List<ProductModel> products = [];
  ProductModel? selected;
  final qtyC = TextEditingController();
  final costC = TextEditingController();
  bool isLoading = true;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { qtyC.dispose(); costC.dispose(); super.dispose(); }

  Future<void> _load() async {
    final d = await sl<ProductLocalDataSource>().getProducts();
    if (mounted) setState(() { products = d; isLoading = false; });
  }

  Future<void> _submit() async {
    if (selected == null) return;
    final q = int.tryParse(qtyC.text) ?? 0;
    final c = double.tryParse(costC.text) ?? 0;
    if (!mounted) return;
    if (q <= 0 || c <= 0) { _msg('أدخل بيانات صحيحة'); return; }
    await sl<ProductLocalDataSource>().addOpeningStock(productId: selected!.id!, quantity: q, costPrice: c);
    if (!mounted) return;
    _msg('تم إضافة مخزون أول المدة');
    qtyC.clear(); costC.clear();
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = const Color(0xFF6C5CE7);

    return PageWrapper(
      title: 'مخزون أول المدة',
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.04)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.15)),
            ),
            child: Column(children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(18)),
                child: Icon(Icons.inventory_rounded, color: color, size: 30),
              ),
              const SizedBox(height: 14),
              const Text('إدخال الرصيد الافتتاحي', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 6),
              Text('أضف الكميات والتكاليف الأولية للمخزون', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 20),

          // Dropdown
          DropdownButtonFormField<ProductModel>(
            initialValue: selected,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'اختر المنتج',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              filled: true, fillColor: theme.cardColor,
            ),
            hint: const Text('اختر المنتج'),
            items: products.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
            onChanged: (v) => setState(() => selected = v),
          ),
          const SizedBox(height: 16),

          // Quantity
          TextField(
            controller: qtyC, keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'الكمية', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), filled: true, fillColor: theme.cardColor),
          ),
          const SizedBox(height: 16),

          // Cost
          TextField(
            controller: costC, keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'سعر التكلفة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), filled: true, fillColor: theme.cardColor),
          ),
          const SizedBox(height: 24),

          // Save Button
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }
}