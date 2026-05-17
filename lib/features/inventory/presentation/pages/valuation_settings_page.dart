import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/core/database/database_helper.dart';
import 'package:mini_inventory_system/features/shared/widgets/page_wrapper.dart';

class ValuationSettingsPage extends StatefulWidget {
  const ValuationSettingsPage({super.key});
  @override
  State<ValuationSettingsPage> createState() => _ValuationSettingsPageState();
}

class _ValuationSettingsPageState extends State<ValuationSettingsPage> {
  String selected = 'WEIGHTED_AVERAGE';
  bool isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = await sl<DatabaseHelper>().database;
    final r = await db.query('settings', where: 'key = ?', whereArgs: ['valuation_method'], limit: 1);
    if (r.isNotEmpty) selected = r.first['value'] as String;
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _save(String m) async {
    final db = await sl<DatabaseHelper>().database;
    await db.update('settings', {'value': m}, where: 'key = ?', whereArgs: ['valuation_method']);
    setState(() => selected = m);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث طريقة التقييم')));
  }

  String _title(String m) => m == 'FIFO' ? 'الوارد أولاً يصرف أولاً (FIFO)' : 'المتوسط المرجح (Weighted Average)';
  String _desc(String m) => m == 'FIFO' ? 'أقدم البضاعة تباع أولاً' : 'متوسط تكلفة جديد بعد كل شراء';
  Color _color(String m) => m == 'FIFO' ? const Color(0xFFFFA502) : const Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    final currentColor = _color(selected);

    return PageWrapper(
      title: 'طريقة التقييم',
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
        const Text('اختر طريقة تقييم المخزون:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        _option('WEIGHTED_AVERAGE'),
        _option('FIFO'),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [currentColor.withValues(alpha: 0.1), currentColor.withValues(alpha: 0.04)]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: currentColor.withValues(alpha: 0.15)),
          ),
          child: Row(children: [
            Container(width: 46, height: 46, decoration: BoxDecoration(color: currentColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.check_circle_rounded, color: currentColor, size: 24)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الطريقة الحالية', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
              const SizedBox(height: 2),
              Text(_title(selected), style: TextStyle(fontWeight: FontWeight.w700, color: currentColor, fontSize: 15)),
              Text(_desc(selected), style: TextStyle(color: currentColor.withValues(alpha: 0.7), fontSize: 12)),
            ])),
          ]),
        ),
      ]),
    );
  }

  Widget _option(String method) {
    final isSel = selected == method;
    final color = _color(method);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isSel ? color.withValues(alpha: 0.06) : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => _save(method),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24, height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isSel ? color : Colors.grey.shade300, width: isSel ? 7 : 2),
                  color: isSel ? color : Colors.transparent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_title(method), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isSel ? color : null)),
                const SizedBox(height: 3),
                Text(_desc(method), style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ])),
              if (isSel) Icon(Icons.check_rounded, color: color, size: 22),
            ]),
          ),
        ),
      ),
    );
  }
}