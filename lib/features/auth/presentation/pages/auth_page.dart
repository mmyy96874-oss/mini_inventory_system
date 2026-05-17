import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart'; // أضف هذه المكتبة لاحقاً

// ==================== جزء Bloc (إدارة الحالة) ====================
// حالات المصادقة
abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccess extends AuthState {}
class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

// الأحداث
abstract class AuthEvent {}

class AuthenticateWithBiometrics extends AuthEvent {}
class AuthenticateWithPassword extends AuthEvent {
  final String password;
  AuthenticateWithPassword(this.password);
}

// الـ BLoC نفسه
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<AuthenticateWithBiometrics>((event, emit) async {
      emit(AuthLoading());
      try {
        final localAuth = LocalAuthentication();
        final authenticated = await localAuth.authenticate(
          localizedReason: 'سجل باستخدام بصمتك للوصول إلى النظام',
          options: AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: true,
          ),
        );
        if (authenticated) {
          emit(AuthSuccess());
        } else {
          emit(AuthFailure('فشل التعرف على البصمة'));
        }
      } catch (e) {
        emit(AuthFailure('البصمة غير مدعومة على هذا الجهاز'));
      }
    });

    on<AuthenticateWithPassword>((event, emit) async {
      emit(AuthLoading());
      await Future.delayed(Duration(seconds: 1)); // محاكاة التحقق

      // تحقق: كلمة السر الافتراضية "admin123" - يمكنك تغييرها لاحقاً
      if (event.password == "admin123") {
        emit(AuthSuccess());
      } else {
        emit(AuthFailure('كلمة السر غير صحيحة'));
      }
    });
  }
}

// ==================== واجهة المستخدم (UI) ====================
class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(),
      child: Scaffold(
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              // ✅ تم التحقق - انتقل إلى الصفحة الرئيسية (شاشة المنتجات)
              Navigator.pushReplacementNamed(context, '/products');
            } else if (state is AuthFailure) {
              // ❌ فشل التحقق - عرض رسالة خطأ
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ✅ الشعار أو الأيقونة
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 80,
                        color: Colors.teal,
                      ),
                      SizedBox(height: 20),

                      // ✅ العنوان الرئيسي
                      Text(
                        'نظام المخزون',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[800],
                        ),
                      ),
                      SizedBox(height: 8),

                      // ✅ العنوان الثانوي
                      Text(
                        'الرجاء التحقق من هويتك',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 40),

                      // ✅ زر البصمة
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          onTap: state is AuthLoading
                              ? null
                              : () => context.read<AuthBloc>().add(AuthenticateWithBiometrics()),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.fingerprint,
                                  size: 60,
                                  color: Colors.teal,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'استخدام البصمة',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'لمسة واحدة للوصول السريع',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // ✅ فاصل "أو"
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                'أو',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                      ),

                      // ✅ حقل كلمة السر
                      TextFormField(
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'كلمة السر',
                          hintText: 'أدخل كلمة السر',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (value) {
                          // تخزين كلمة السر مؤقتاً
                          _password = value;
                        },
                      ),
                      SizedBox(height: 20),

                      // ✅ زر تأكيد الدخول
                      ElevatedButton(
                        onPressed: state is AuthLoading
                            ? null
                            : () {
                          if (_password != null && _password!.isNotEmpty) {
                            context.read<AuthBloc>().add(AuthenticateWithPassword(_password!));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('الرجاء إدخال كلمة السر')),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: state is AuthLoading
                            ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          'تأكيد الدخول',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                      SizedBox(height: 16),

                      // ✅ رابط "نسيت كلمة السر"
                      TextButton(
                        onPressed: () {
                          // عرض نافذة منبثقة لإعادة تعيين كلمة السر
                          _showResetPasswordDialog(context);
                        },
                        child: Text(
                          'نسيت كلمة السر ؟',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// متغير لحفظ كلمة السر (مؤقت)
String? _password;

// دالة لعرض نافذة إعادة تعيين كلمة السر
void _showResetPasswordDialog(BuildContext context) {
  TextEditingController resetController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('إعادة تعيين كلمة السر'),
      content: TextField(
        controller: resetController,
        obscureText: true,
        decoration: InputDecoration(
          hintText: 'أدخل كلمة السر الجديدة',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            // في تطبيق حقيقي، يجب حفظ كلمة السر الجديدة بشكل آمن
            print('كلمة السر الجديدة: ${resetController.text}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تم تغيير كلمة السر بنجاح')),
            );
            Navigator.pop(context);
          },
          child: Text('حفظ'),
        ),
      ],
    ),
  );
}