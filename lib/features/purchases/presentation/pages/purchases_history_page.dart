import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_all_purchases.dart';
import '../../../../features/shared/widgets/page_wrapper.dart';
import '../../../../features/shared/widgets/empty_state.dart';
import '../../../../features/shared/widgets/app_shimmer.dart';

class PurchasesHistoryPage extends StatefulWidget {
  const PurchasesHistoryPage({super.key});
  @override
  State<PurchasesHistoryPage> createState() => _PurchasesHistoryPageState();
}

class _PurchasesHistoryPageState extends State<PurchasesHistoryPage> {
  List<Map<String, dynamic>> purchases = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await sl<GetAllPurchases>()(NoParams());
    if (!mounted) return;
    r.fold(
          (_) => setState(() { purchases = []; isLoading = false; }),
          (d) => setState(() { purchases = d; isLoading = false; }),
    );
  }

  String _fmt(String v) {
    final d = DateTime.tryParse(v);
    if (d == null) return v;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PageWrapper(
      title: 'سجل المشتريات',
      child: isLoading
          ? ListView(padding: const EdgeInsets.all(16), children: List.generate(4, (i) => const Padding(padding: EdgeInsets.only(bottom: 8), child: AppShimmer(height: 80, radius: 18))))
          : RefreshIndicator(
        onRefresh: _load,
        child: purchases.isEmpty
            ? ListView(children: const [SizedBox(height: 200), EmptyState(icon: Icons.shopping_cart_rounded, title: 'لا توجد مشتريات', subtitle: 'سجل المشتريات فارغ')])
            : ListView.builder(
          padding: const EdgeInsets.all(16), itemCount: purchases.length,
          itemBuilder: (c, i) {
            final p = purchases[i];
            final type = p['payment_type'] as String? ?? 'CASH';
            final color = type == 'CASH' ? const Color(0xFF00CEC9) : const Color(0xFFFFA502);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.grey.withValues(alpha: 0.06))),
              child: Row(children: [
                Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.shopping_cart_rounded, color: color, size: 22)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('${p['invoice_number']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const Spacer(),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)), child: Text(type == 'CASH' ? '💵 نقدي' : '📋 آجل', style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600))),
                  ]),
                  const SizedBox(height: 4),
                  Text('🏭 ${p['supplier_name'] ?? 'غير محدد'} | 📅 ${_fmt(p['purchase_date'] as String)}', style: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500, fontSize: 12)),
                  Text('💰 ${(p['total_amount'] as num).toStringAsFixed(2)} ريال', style:const TextStyle(color: Color(0xFF6C5CE7), fontWeight: FontWeight.w700, fontSize: 14)),
                ])),
              ]),
            );
          },
        ),
      ),
    );
  }
}