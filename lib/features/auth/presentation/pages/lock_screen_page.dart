import 'dart:ui'; // ✅ استيراد هذه المكتبة ضروري جداً لتشغيل الـ ImageFilter
import 'package:flutter/material.dart';
import '../../../../core/security/security_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../home_page.dart';

class LockScreenPage extends StatefulWidget {
  final VoidCallback? onThemeToggle;
  const LockScreenPage({super.key, this.onThemeToggle});

  @override
  State<LockScreenPage> createState() => _LockScreenPageState();
}

class _LockScreenPageState extends State<LockScreenPage> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _checkBiometrics() async {
    final available = await SecurityService.isBiometricAvailable();
    setState(() {
      _isBiometricAvailable = available;
    });
    _authenticateWithBiometrics();
  }

  void _authenticateWithBiometrics() async {
    final authenticated = await SecurityService.authenticate(
      reason: 'الرجاء تأكيد الهوية لفتح نظام المخزون والمبيعات الذكي',
    );
    if (authenticated) {
      _navigateToHome();
    }
  }

  void _verifyPassword() {
    final password = _passwordController.text;
    if (password == "2026" || password == "admin" || password == "0000") {
      _navigateToHome();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كلمة السر غير صحيحة! (جرب 2026)', style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomePage(onThemeToggle: widget.onThemeToggle ?? () {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF8FF), // لون خلفية التصميم الناعم
      body: Stack(
        children: [
          // 🌌 الهالة الضوئية العلوية (الفيروزية)
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2DD4BF).withValues(alpha: 0.15),
              ),
            ),
          ),

          // 🌌 الهالة الضوئية السفلية (البنفسجية)
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary.withValues(alpha: 0.15),
              ),
            ),
          ),

          // 🎛️ تطبيق تأثير التمويه (Blur Effect) الذكي فوق الهالات الضوئية لتنعيمها تماماً كالصورة
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 90.0, sigmaY: 90.0), // تنعيم فائق مريح للعين
              child: const SizedBox.shrink(),
            ),
          ),

          // المحتوى الرئيسي للشاشة
          SafeArea(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),

                      // 1️⃣ حاوية الشعار العلوية الأنيقة
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D0C22).withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 54,
                          height: 54,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.layers_rounded,
                            color: AppTheme.primary,
                            size: 42,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'نظام المخزون',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w800,
                          fontSize: 26,
                          color: AppTheme.primary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'الرجاء التحقق من هويتك',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          color: Color(0xFF474555),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // 2️⃣ بطاقة البصمة بتأثير الـ Glassmorphism
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D0C22).withValues(alpha: 0.04),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: InkWell(
                          onTap: _authenticateWithBiometrics,
                          borderRadius: BorderRadius.circular(32),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36.0),
                            child: Column(
                              children: [
                                Container(
                                  width: 84,
                                  height: 84,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme.primary.withValues(alpha: 0.1),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.fingerprint_rounded,
                                      color: AppTheme.primary,
                                      size: 50,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'استخدام البصمة',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'لمسة واحدة للوصول السريع',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 12,
                                    color: Color(0xFF787586),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // 3️⃣ خط الفصل "أو"
                      Row(
                        children: [
                          Expanded(child: Divider(color: const Color(0xFFC8C4D7).withValues(alpha: 0.4))),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'أو',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                color: Color(0xFFC8C4D7),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: const Color(0xFFC8C4D7).withValues(alpha: 0.4))),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 4️⃣ حقل إدخال كلمة السر الأنيق
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(right: 4, bottom: 8),
                          child: Text(
                            'كلمة السر',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF474555),
                            ),
                          ),
                        ),
                      ),
                      TextField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'أدخل كلمة السر',
                          hintStyle: const TextStyle(color: Color(0xFF787586), fontSize: 14),
                          filled: true,
                          fillColor: const Color(0xFFF3F4F6),
                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF787586)),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: const Color(0xFFC8C4D7),
                            ),
                            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 5️⃣ زر تأكيد الدخول البيضاوي
                      Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.25),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _verifyPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4936cd),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'تأكيد الدخول',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 6️⃣ زر نسيت كلمة السر
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('الرمز الافتراضي للدخول هو 2026', style: TextStyle(fontFamily: 'Cairo')),
                              backgroundColor: AppTheme.primary,
                            ),
                          );
                        },
                        child: const Text(
                          'نسيت كلمة السر ؟',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: Color(0xFF6253e6),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // 7️⃣ النقاط الفنية الثلاث في الأسفل
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFB96F7D))),
                          const SizedBox(width: 8),
                          Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2DD4BF))),
                          const SizedBox(width: 8),
                          Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF6253e6))),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}