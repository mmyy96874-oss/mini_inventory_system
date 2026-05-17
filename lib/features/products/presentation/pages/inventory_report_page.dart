import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_shimmer.dart';

class InventoryReportPage extends StatefulWidget {
  const InventoryReportPage({super.key});
  @override
  State<InventoryReportPage> createState() => _InventoryReportPageState();
}

class _InventoryReportPageState extends State<InventoryReportPage> {
  List<Product> products = [];
  bool isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final r = await sl<GetProducts>()(NoParams());
    if (!mounted) return;
    r.fold((_) => setState(() { products = []; isLoading = false; }), (d) => setState(() { products = d; isLoading = false; }));
  }

  double get totalValue => products.fold(0, (s, p) => s + (p.quantity * p.averageCost));
  int get lowCount => products.where((p) => p.isLowStock).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PageWrapper(
      title: 'تقرير المخزون',
      child: isLoading
          ? ListView(padding: const EdgeInsets.all(16), children: List.generate(4, (i) => const Padding(padding: EdgeInsets.only(bottom: 8), child: AppShimmer(height: 80, radius: 18))))
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          // Stats Header
          Row(children: [
            Expanded(child: _stat('📦 المنتجات', '${products.length}', const Color(0xFF6C5CE7))),
            const SizedBox(width: 10),
            Expanded(child: _stat('⚠️ منخفض', '$lowCount', const Color(0xFFFF6B6B))),
          ]),
          const SizedBox(height: 10),
          _stat('💰 قيمة المخزون', totalValue.toStringAsFixed(2), const Color(0xFF00CEC9)),
          const SizedBox(height: 20),

          if (products.isEmpty)
            const EmptyState(icon: Icons.assessment_rounded, title: 'لا توجد منتجات', subtitle: 'المخزون فارغ')
          else
            ...products.map((p) {
              final iv = p.quantity * p.averageCost;
              final color = p.isLowStock ? const Color(0xFFFF6B6B) : const Color(0xFF00CEC9);
              final status = p.isLowStock ? '⚠️ منخفض' : '✅ متوفر';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.06)),
                ),
                child: Row(children: [
                  Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.inventory_2_rounded, color: color, size: 20)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)), child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600))),
                    ]),
                    const SizedBox(height: 4),
                    Text('الكمية: ${p.quantity} | المتاح: ${p.availableQuantity} | التكلفة: ${p.averageCost.toStringAsFixed(2)} | البيع: ${p.salePrice}', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                  ])),
                  const SizedBox(width: 8),
                   Text(iv.toStringAsFixed(0), style: const TextStyle(color: Color(0xFF6C5CE7), fontWeight: FontWeight.w700, fontSize: 14)),
                ]),
              );
            }),
        ]),
      ),
    );
  }

  Widget _stat(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: 0.15))),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.trending_up_rounded, color: color, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 12)),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w700)),
        ])),
      ]),
    );
  }
}