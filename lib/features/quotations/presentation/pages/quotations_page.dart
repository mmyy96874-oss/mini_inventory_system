import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sale_from_quotation.dart';
import 'package:mini_inventory_system/features/quotations/domain/usecases/get_all_quotations.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/features/shared/widgets/empty_state.dart';
import 'package:mini_inventory_system/features/shared/widgets/app_shimmer.dart';

class QuotationsPage extends StatefulWidget {
  const QuotationsPage({super.key});
  @override
  State<QuotationsPage> createState() => _QuotationsPageState();
}

class _QuotationsPageState extends State<QuotationsPage> {
  List<Map<String, dynamic>> quotations = [];
  bool isLoading = true;
  bool isConverting = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => isLoading = true);
    final r = await sl<GetAllQuotations>()(NoParams());
    if (!mounted) return;
    r.fold((_) => setState(() { quotations = []; isLoading = false; }), (d) => setState(() { quotations = d; isLoading = false; }));
  }

  Future<void> _convert(int id) async {
    setState(() => isConverting = true);
    final r = await sl<CreateSaleFromQuotation>()(id);
    if (!mounted) return;
    r.fold((f) { setState(() => isConverting = false); _msg(f.toString()); }, (_) async { setState(() => isConverting = false); _msg('تم تحويل عرض السعر إلى فاتورة'); await _load(); });
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  String _fmt(String v) { final d = DateTime.tryParse(v); if (d == null) return v; return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}'; }
  Color _statusColor(String s) => s == 'INVOICED' ? const Color(0xFF00CEC9) : s == 'DRAFT' ? const Color(0xFF6C5CE7) : const Color(0xFF9E9E9E);
  String _statusText(String s) => s == 'INVOICED' ? '✅ تم' : s == 'DRAFT' ? '📝 مسودة' : s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PageWrapper(
      title: 'سجل عروض الأسعار',
      child: isLoading
          ? ListView(padding: const EdgeInsets.all(16), children: List.generate(4, (i) => const Padding(padding: EdgeInsets.only(bottom: 8), child: AppShimmer(height: 100, radius: 18))))
          : RefreshIndicator(
        onRefresh: () async => await _load(),
        child: quotations.isEmpty
            ? ListView(children: const [SizedBox(height: 200), EmptyState(icon: Icons.request_quote_rounded, title: 'لا توجد عروض أسعار', subtitle: 'سجل العروض فارغ')])
            : ListView.builder(
          padding: const EdgeInsets.all(16), itemCount: quotations.length,
          itemBuilder: (c, i) {
            final q = quotations[i];
            final status = q['status'] as String? ?? 'DRAFT';
            final id = q['id'] as int;
            final isOpen = status != 'INVOICED';
            final color = _statusColor(status);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isOpen ? color.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.06)),
              ),
              child: Column(children: [
                Row(children: [
                  Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.request_quote_rounded, color: color, size: 22)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('${q['quotation_number']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const Spacer(),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)), child: Text(_statusText(status), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600))),
                    ]),
                    const SizedBox(height: 4),
                    Text('👤 ${q['customer_name'] ?? 'غير محدد'} | 📅 ${_fmt(q['quotation_date'] as String)}', style: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500, fontSize: 12)),
                  ])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Text('💰 ${(q['total_amount'] as num).toStringAsFixed(2)} ريال', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF6C5CE7))),
                  const Spacer(),
                  if (isOpen)
                    ElevatedButton.icon(
                      onPressed: isConverting ? null : () => _convert(id),
                      icon: const Icon(Icons.receipt_long_rounded, size: 16),
                      label: const Text('تحويل', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                ]),
              ]),
            );
          },
        ),
      ),
    );
  }
}