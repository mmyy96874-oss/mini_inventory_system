import 'package:flutter/material.dart';
import 'package:mini_inventory_system/core/di/injection_container.dart' as di;
import 'package:mini_inventory_system/core/theme/app_theme.dart';
import 'package:mini_inventory_system/features/auth/presentation/pages/lock_screen_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  // 💡 ملاحظة: بما أن تغيير الثيم يتم إدارته من الـ HomePage عبر دالة الـ Callback،
  // فقد قمنا مسبقاً بإعداد LockScreenPage لتعبر بأمان وتلبي متطلبات الـ HomePage.
  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'نظام إدارة المخزون والمبيعات',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      // ✅ تم الإصلاح: جعل شاشة القفل هي البداية المستقلة والتطبيق سيعبر منها للرئيسية تلقائياً
      home: const LockScreenPage(),
    );
  }
}