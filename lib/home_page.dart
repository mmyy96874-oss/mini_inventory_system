import 'package:flutter/material.dart';
import 'package:mini_inventory_system/features/categories/presentation/pages/categories_page.dart';
import 'package:mini_inventory_system/features/products/presentation/pages/products_page.dart';
import 'package:mini_inventory_system/features/customers/presentation/pages/customers_page.dart';
import 'package:mini_inventory_system/features/sales/presentation/pages/create_sale_page.dart';
import 'package:mini_inventory_system/features/sales/presentation/pages/dashboard_page.dart';
import 'package:mini_inventory_system/features/sales/presentation/pages/sales_history_page.dart';
import 'package:mini_inventory_system/features/sales/presentation/pages/sales_orders_page.dart';
import 'package:mini_inventory_system/features/quotations/presentation/pages/create_quotation_page.dart';
import 'package:mini_inventory_system/features/quotations/presentation/pages/quotations_page.dart';
import 'package:mini_inventory_system/features/sales/presentation/pages/create_sales_order_page.dart';
import 'package:mini_inventory_system/features/inventory/presentation/pages/valuation_settings_page.dart';
import 'package:mini_inventory_system/features/inventory/presentation/pages/opening_stock_page.dart';
import 'package:mini_inventory_system/features/products/presentation/pages/inventory_report_page.dart';
import 'package:mini_inventory_system/features/products/presentation/pages/low_stock_report_page.dart';
import 'package:mini_inventory_system/features/suppliers/presentation/pages/suppliers_page.dart';
import 'package:mini_inventory_system/features/purchases/presentation/pages/create_purchase_page.dart';
import 'package:mini_inventory_system/features/purchases/presentation/pages/purchases_history_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onThemeToggle;
  const HomePage({super.key, required this.onThemeToggle});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  int _notificationCount = 0; // يستقبل التحديثات عبر إدارة الحالة الـ Bloc لاحقاً بشكل آمن

  static const _tabs = [
    _Tab('الرئيسية', Icons.home_rounded),
    _Tab('المخزون', Icons.inventory_2_rounded),
    _Tab('العملاء', Icons.people_rounded),
    _Tab('الموردين', Icons.business_rounded),
    _Tab('المبيعات', Icons.shopping_cart_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(_tabs[_currentIndex].title),
          centerTitle: true,
          actions: [
            // ✅ أيقونة الإشعارات
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded),
                  onPressed: () => _nav(const LowStockReportPage()),
                ),
                if (_notificationCount > 0)
                  Positioned(
                    right: 6, top: 6,
                    child: Container(
                      width: 18, height: 18,
                      decoration: const BoxDecoration(color: Color(0xFFFF6B6B), shape: BoxShape.circle),
                      child: Center(
                        child: Text(
                          '$_notificationCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            // ✅ تبديل الوضع (الليلي / النهاري)
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFF6C5CE7).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: isDark ? Colors.amber : const Color(0xFF6C5CE7)),
                onPressed: widget.onThemeToggle,
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: _buildPage(_currentIndex),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_tabs.length, (index) {
                  final isSelected = _currentIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _currentIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF6C5CE7).withValues(alpha: 0.08) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_tabs[index].icon, color: isSelected ? const Color(0xFF6C5CE7) : Colors.grey.shade400, size: 22),
                        const SizedBox(height: 2),
                        Text(
                          _tabs[index].title,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF6C5CE7) : Colors.grey.shade400,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ]),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0: return _buildHomeTab();
      case 1: return _buildInventoryTab();
      case 2: return const CustomersPage();
      case 3: return const SuppliersPage();
      case 4: return _buildSalesTab();
      default: return const SizedBox();
    }
  }

  Widget _buildHomeTab() {
    return Column(children: [
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // ✅ تم الإصلاح هنا: استدعاء نظيف ومطابق تماماً للـ Constructor بدون بارامتر مفقود
          const DashboardPage(),
          const SizedBox(height: 24),
          _sectionTitle('السجلات'),
          _linkCard('سجل الفواتير', Icons.list_alt_rounded, 0xFF6C5CE7, () => _nav(const SalesHistoryPage())),
          _linkCard('سجل أوامر البيع', Icons.assignment_turned_in_rounded, 0xFFFFA502, () => _nav(const SalesOrdersPage())),
          _linkCard('سجل عروض الأسعار', Icons.playlist_add_check_rounded, 0xFF00CEC9, () => _nav(const QuotationsPage())),
          const SizedBox(height: 80),
        ]),
      )),
    ]);
  }

  Widget _buildInventoryTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _linkCard('التصنيفات', Icons.category_rounded, 0xFFFFA502, () => _nav(const CategoriesPage())),
      _linkCard('المنتجات', Icons.inventory_2_rounded, 0xFF00CEC9, () => _nav(const ProductsPage())),
      _linkCard('مخزون أول المدة', Icons.inventory_rounded, 0xFF6C5CE7, () => _nav(const OpeningStockPage())),
      _linkCard('طريقة التقييم', Icons.calculate_rounded, 0xFFFFA502, () => _nav(const ValuationSettingsPage())),
      const SizedBox(height: 20),
      _sectionTitle('التقارير'),
      _linkCard('تقرير المخزون', Icons.assessment_rounded, 0xFF6C5CE7, () => _nav(const InventoryReportPage())),
      _linkCard('تنبيه نقص المخزون', Icons.warning_rounded, 0xFFFF6B6B, () => _nav(const LowStockReportPage())),
    ]);
  }

  Widget _buildSalesTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _linkCard('فاتورة بيع', Icons.receipt_long_rounded, 0xFF6C5CE7, () => _nav(const CreateSalePage())),
      _linkCard('أمر بيع', Icons.assignment_rounded, 0xFFFFA502, () => _nav(const CreateSalesOrderPage())),
      _linkCard('عرض سعر', Icons.request_quote_rounded, 0xFF00CEC9, () => _nav(const CreateQuotationPage())),
      const SizedBox(height: 20),
      _sectionTitle('المشتريات'),
      _linkCard('فاتورة شراء', Icons.add_shopping_cart_rounded, 0xFF00CEC9, () => _nav(const CreatePurchasePage())),
      _linkCard('سجل المشتريات', Icons.receipt_long_rounded, 0xFFFFA502, () => _nav(const PurchasesHistoryPage())),
    ]);
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: const Color(0xFF6C5CE7), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ]),
    );
  }

  Widget _linkCard(String title, IconData icon, int color, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: theme.cardColor, borderRadius: BorderRadius.circular(14),
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
          child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: Color(color).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Color(color), size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
            Icon(Icons.chevron_left_rounded, color: Colors.grey.shade400, size: 18),
          ])),
        ),
      ),
    );
  }

  void _nav(Widget page) async {
    await Navigator.push(context, PageRouteBuilder(
      pageBuilder: (_, a, __) => page,
      transitionsBuilder: (_, a, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
        ),
        child: FadeTransition(opacity: a, child: child),
      ),
      transitionDuration: const Duration(milliseconds: 250),
    ));
    setState(() {});
  }
}

class _Tab { const _Tab(this.title, this.icon); final String title; final IconData icon; }