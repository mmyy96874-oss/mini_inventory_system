import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 👋 ترحيب علوي فاخر
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مرحباً، المسؤول 👋',
                    style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 22, color: AppTheme.primary),
                  ),
                  Text(
                    'إليك حالة المخازن والمبيعات اليوم',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
              // جرس تنبيهات متوهج خفيف
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
                ),
                child: const Badge(
                  label: Text('3'),
                  child: Icon(Icons.notifications_none_rounded, color: AppTheme.primary),
                ),
              )
            ],
          ),
          const SizedBox(height: 24),

          // 📊 شبكة الكروت الإحصائية (Grid Cards) - متطابقة مع ألوان الـ Design
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _buildStatCard('إجمالي المبيعات', '14,250 ر.س', Icons.payments_rounded, const Color(0xFF6253e6), Colors.white),
              _buildStatCard('المنتجات بالمخزن', '1,240 قطعة', Icons.inventory_2_rounded, Colors.white, AppTheme.primary),
              _buildStatCard('مخزون منخفض', '8 أصناف', Icons.warning_amber_rounded, Colors.white, AppTheme.warning),
              _buildStatCard('الموردين النشطين', '24 مورد', Icons.local_shipping_rounded, Colors.white, const Color(0xFF2DD4BF)),
            ],
          ),
          const SizedBox(height: 24),

          // 📈 رسم بياني تقريبي للمبيعات والأرباح
          const Text(
            'مخطط المبيعات الأسبوعي',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x0F1A1930)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('معدل النمو +12%', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF2DD4BF), fontWeight: FontWeight.bold)),
                    Text('مايو 2026', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey.shade400, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 20),
                // محاكاة لأعمدة بيانية أنيقة (Bar Chart Preview)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildBar(40, 'سبت'),
                    _buildBar(70, 'أحد'),
                    _buildBar(110, 'اثنين', isSelected: true),
                    _buildBar(60, 'ثلاثاء'),
                    _buildBar(90, 'أربعاء'),
                    _buildBar(130, 'خميس'),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ⚠️ قائمة المنتجات الحرجة (مخزون منخفض)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'تنبيهات المخزون الحرج',
                style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 16),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('عرض الكل', style: TextStyle(fontFamily: 'Cairo', color: AppTheme.primary)),
              )
            ],
          ),
          const SizedBox(height: 8),
          _buildCriticalStockItem('أرز بسمتي درجة أولى', 'باقي 3 قطع فقط', AppTheme.danger),
          _buildCriticalStockItem('زيت طهي نقي 1.5 لتر', 'باقي 5 قطع فقط', AppTheme.warning),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color bg, Color accentColor) {
    final isWhite = bg == Colors.white;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: isWhite ? Border.all(color: const Color(0x0F1A1930)) : null,
        boxShadow: [
          BoxShadow(
            color: (isWhite ? Colors.black : bg).withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: isWhite ? Colors.grey.shade600 : Colors.white.withValues(alpha: 0.74))),              Icon(icon, color: isWhite ? accentColor : Colors.white, size: 22),
            ],
          ),
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.bold, color: isWhite ? Colors.black : Colors.white)),
        ],
      ),
    );
  }

  Widget _buildBar(double height, String label, {bool isSelected = false}) {
    return Column(
      children: [
        Container(
          width: 24,
          height: height,
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildCriticalStockItem(String name, String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(Icons.production_quantity_limits_rounded, color: color, size: 20),
        ),
        title: Text(name, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(status, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: color)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      ),
    );
  }
}