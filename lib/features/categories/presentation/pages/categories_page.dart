import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ✅ استيراد الثيم المشترك للحزمة
import 'package:mini_inventory_system/core/theme/app_theme.dart';

// ✅ المسارات الثابتة للمكونات المشتركة داخل الـ core التي قمنا بإنشائها
import 'package:mini_inventory_system/core/widgets/page_wrapper.dart';
import 'package:mini_inventory_system/core/widgets/app_shimmer.dart';
import 'package:mini_inventory_system/core/widgets/empty_state.dart';

// ✅ استيراد ملفات الـ Bloc للميزة الحالية
import '../bloc/category_bloc.dart';
import '../bloc/category_state.dart';
import '../bloc/category_event.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageWrapper(
      title: 'مجموعات الأصناف الرئيسية',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // فتح نافذة منبثقة سريعة لإدخال اسم المجموعة
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.category_rounded, color: Colors.white),
        label: const Text(
          'مجموعة جديدة',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                // 🔄 تعديل اسم الحالة لتطابق ملف الـ Bloc لديك
                if (state is CategoryLoading) {
                  return const AppShimmer();
                }
                // 🔄 تعديل اسم الحالة لتطابق ملف الـ Bloc لديك
                else if (state is CategoryLoaded) {
                  final categories = state.categories;
                  if (categories.isEmpty) {
                    return const EmptyState(message: 'لا توجد أي مجموعات معرفة حالياً.');
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.grey.withOpacity(0.2)),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primary.withOpacity(0.1),
                            child: const Icon(Icons.folder_open_rounded, color: AppTheme.primary),
                          ),
                          title: Text(
                            cat.name,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            cat.description ?? 'بدون وصف إضافي تفصيلي',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_left_rounded, color: Colors.grey),
                        ),
                      );
                    },
                  );
                }
                // 🔄 تعديل اسم الحالة لتطابق ملف الـ Bloc لديك
                else if (state is CategoryError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(fontFamily: 'Cairo'),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }
}