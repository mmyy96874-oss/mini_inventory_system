import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_shimmer.dart';

class LowStockReportPage extends StatefulWidget {
  const LowStockReportPage({super.key});
  @override
  State<LowStockReportPage> createState() => _LowStockReportPageState();
}

class _LowStockReportPageState extends State<LowStockReportPage> {
  List<Product> items = [];
  bool isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final r = await sl<GetProducts>()(NoParams());
    if (!mounted) return;
    r.fold((_) => setState(() { items = []; isLoading = false; }), (d) => setState(() { items = d.where((p) => p.isLowStock).toList(); isLoading = false; }));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = const Color(0xFFFF6B6B);

    return PageWrapper(
      title: 'تنبيه نقص المخزون',
      child: isLoading
          ? ListView(padding: const EdgeInsets.all(16), children: List.generate(4, (i) => const Padding(padding: EdgeInsets.only(bottom: 8), child: AppShimmer(height: 80, radius: 18))))
          : RefreshIndicator(
        onRefresh: _load,
        child: items.isEmpty
            ? ListView(children: const [SizedBox(height: 200), EmptyState(icon: Icons.check_circle_rounded, title: 'المخزون ممتاز!', subtitle: 'لا توجد منتجات منخفضة المخزون')])
            : ListView.builder(
          padding: const EdgeInsets.all(16), itemCount: items.length,
          itemBuilder: (c, i) {
            final p = items[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.15)),
              ),
              child: Row(children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.warning_rounded, color: Color(0xFFFF6B6B), size: 20)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('الكمية: ${p.quantity} | المتاح: ${p.availableQuantity} | الحد الأدنى: ${p.minStock}', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${p.quantity}', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 18)),
                  Text('قطعة', style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
                ]),
              ]),
            );
          },
        ),
      ),
    );
  }
}