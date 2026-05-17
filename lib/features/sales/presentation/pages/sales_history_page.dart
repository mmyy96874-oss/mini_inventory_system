import 'package:flutter/material.dart';
import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/get_all_sales.dart';
import 'package:mini_inventory_system/features/sales/presentation/pages/sale_details_page.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_shimmer.dart';

class SalesHistoryPage extends StatefulWidget {
  const SalesHistoryPage({super.key});
  @override
  State<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends State<SalesHistoryPage> {
  List<Map<String, dynamic>> sales = [];
  bool isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final r = await sl<GetAllSales>()(NoParams());
    if (!mounted) return;
    r.fold((_) => setState(() { sales = []; isLoading = false; }), (d) => setState(() { sales = d; isLoading = false; }));
  }

  String _fmt(String v) {
    final d = DateTime.tryParse(v);
    if (d == null) return v;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String _statusText(String? type) => type == 'CASH' ? '💰 نقدي' : '📋 آجل';
  Color _statusColor(String? type) => type == 'CASH' ? const Color(0xFF00CEC9) : const Color(0xFFFFA502);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PageWrapper(
      title: 'سجل الفواتير',
      child: isLoading
          ? ListView(padding: const EdgeInsets.all(16), children: List.generate(5, (i) => const Padding(padding: EdgeInsets.only(bottom: 8), child: AppShimmer(height: 90, radius: 18))))
          : RefreshIndicator(
        onRefresh: _load,
        child: sales.isEmpty
            ? ListView(children: const [SizedBox(height: 200), EmptyState(icon: Icons.receipt_long_rounded, title: 'لا توجد فواتير', subtitle: 'سجل الفواتير فارغ')])
            : ListView.builder(
          padding: const EdgeInsets.all(16), itemCount: sales.length,
          itemBuilder: (c, i) {
            final s = sales[i];
            final type = s['payment_type'] as String? ?? 'CREDIT';
            final color = _statusColor(type);
            final inv = '${s['invoice_number']}';
            final customer = s['customer_name'] ?? 'غير محدد';
            final date = _fmt(s['sale_date'] as String);
            final total = (s['total_amount'] as num).toStringAsFixed(2);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.06)),
              ),
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SaleDetailsPage(saleId: s['id'] as int, invoiceNumber: s['invoice_number'] as String, customerName: s['customer_name'] as String? ?? 'غير محدد', date: s['sale_date'] as String, total: (s['total_amount'] as num).toDouble()))),
                child: Row(children: [
                  // أيقونة
                  Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)), child: Icon(type == 'CASH' ? Icons.money_rounded : Icons.credit_card_rounded, color: color, size: 22)),
                  const SizedBox(width: 14),
                  // تفاصيل
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(inv, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const Spacer(),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)), child: Text(_statusText(type), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600))),
                    ]),
                    const SizedBox(height: 6),
                    Text('👤 $customer  📅 $date', style: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('💰 $total ريال', style: const TextStyle(color: Color(0xFF6C5CE7), fontWeight: FontWeight.w700, fontSize: 14)),
                  ])),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_left_rounded, color: Colors.grey.shade400, size: 20),
                ]),
              ),
            );
          },
        ),
      ),
    );
  }
}