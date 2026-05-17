import 'package:flutter/material.dart';

class AppTheme {
  // ================= لوحة ألوان Luminous Theme الرسمية والمطورة =================
  static const Color primary = Color(0xFF4936cd);       // البنفسجي الأساسي الحاد
  static const Color primaryContainer = Color(0xFF6253e6); // بنفسجي حاويات البيانات
  static const Color secondary = Color(0xFF735c00);     // ذهبي/خردلي خفيف
  static const Color accent = Color(0xFF00CEC9);        // الفيروزي (للأصناف المتوفرة)
  static const Color warning = Color(0xFFFFA502);       // البرتقالي (للمخزون المنخفض)
  static const Color danger = Color(0xFFFF6B6B);        // الأحمر (للنفاذ والأخطاء)

  // ألوان الخلفيات والأسطح والنوافذ (Corporate Modern)
  static const Color bgLight = Color(0xFFFCF8FF);       // خلفية مائلة للبنفسجي خفيفة جداً ومريحة
  static const Color surfaceLight = Colors.white;
  static const Color cardLight = Colors.white;
  static const Color onSurface = Color(0xFF1A1930);     // اللون الداكن للنصوص والرموز العلوية
  static const Color outlineVariant = Color(0xFFC8C4D7); // رمادي بنفسجي للحواف الناعمة

  // ألوان الوضع المظلم (Dark Mode المتناسق)
  static const Color bgDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF252525);

  // أبعاد الأشكال المستوحاة من الواجهة (Shapes & Metrics)
  static const double radiusCard = 24.0;     // حواف دائرية عريضة جداً وعصرية للبطاقات (2XL)
  static const double radiusInput = 16.0;    // حواف حقول الإدخال
  static const double radiusButton = 100.0;  // أزرار بيضاوية كاملة (Pill Shape) كالموجودة بالصورة

  // ================= ثيم الوضع الفاتح المتطابق مع الصورة (Light Theme) =================
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primary,
      scaffoldBackgroundColor: bgLight,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        surface: surfaceLight,
        error: danger,
        onSurface: onSurface,
      ),

      // تصميم خطوط التطبيق الافتراضية
      fontFamily: 'Cairo',

      // تصميم شريط التطبيق العلوي (AppBar) - مطابق للصورة الشفافة والنصوص العريضة
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: onSurface, size: 24),
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: onSurface,
        ),
      ),

      // تصميم البطاقات (Cards) - محاكاة تأثير الظل المحيطي الناعم جداً (Ambient Shadow)
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: Color(0x0F1A1930), width: 1), // حواف ناعمة شفافة تفصل البطاقة
        ),
      ),

      // تصميم الأزرار الرئيسية (Elevated Buttons) - لتصبح بيضاوية كاملة وبنفسجية لامعة كالمرسومة
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: primary.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton), // تصميم بيضاوي كامل (Pill)
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // تصميم الحقول النصية (TextFields) - تماماً مثل حقل "أدخل كلمة السر" الرمادي الناعم بالصورة
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF3F4F6), // رمادي فاتح وناعم جداً مريح للعين
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.grey),
        labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: onSurface),
        prefixIconColor: Colors.grey.shade600,
        suffixIconColor: Colors.grey.shade400,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide.none, // إخفاء الحواف الحادة الافتراضية
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: primary, width: 2), // حواف بنفسجية عند الضغط والكتابة
        ),
      ),
    );
  }

  // ================= ثيم الوضع المظلم (Dark Theme) =================
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primary,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surfaceDark,
        error: danger,
      ),
      fontFamily: 'Cairo',

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white, size: 24),
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.05), width: 1),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
          textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
    );
  }
}