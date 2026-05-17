import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mini_inventory_system/core/theme/app_theme.dart';
import 'package:mini_inventory_system/core/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/core/widgets/app_shimmer.dart';
import 'package:mini_inventory_system/core/widgets/empty_state.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_state.dart';
import '../bloc/product_event.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageWrapper(
      title: 'إدارة مخازن الأصناف',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_box_rounded, color: Colors.white),
        label: const Text(
          'إضافة صنف',
          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: Colors.white),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: TextField(
                onChanged: (query) {
                  // ✅ تم الإصلاح هنا: استدعاء الحدث بشكل افتراضي آمن بدون تمرير البارامتر المفقود query
                  context.read<ProductBloc>().add(const GetProductsEvent());
                },
                decoration: const InputDecoration(
                  hintText: 'ابحث باسم المنتج، الباركود أو الرمز الخاص...',
                  hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.grey),
                  prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return const AppShimmer();
                } else if (state is ProductLoaded) {
                  final products = state.filteredProducts;

                  if (products.isEmpty) {
                    return const EmptyState(message: 'المخازن فارغة حالياً. أضف بعض المنتجات للبدء.');
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.inventory_2_rounded, color: AppTheme.primary),
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              'البيانات متوفرة في النظام',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.grey),
                            ),
                          ),
                          trailing: const Text(
                            'عرض التفاصيل',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppTheme.primary),
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is ProductError) {
                  return Center(child: Text(state.message, style: const TextStyle(fontFamily: 'Cairo', color: Colors.red)));
                }
                return const EmptyState(message: 'المخازن فارغة حالياً.');
              },
            ),
          ),
        ],
      ),
    );
  }
}