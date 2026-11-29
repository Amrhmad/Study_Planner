
import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء الواجهات
import 'package:study_planner/screens/home_screen.dart'; // استيراد الشاشة الرئيسية بعد تسجيل الدخول
import '../main.dart'; // استيراد الملف الرئيسي للوصول إلى الألوان
import '../app_state.dart'; // استيراد بيانات التطبيق والتحقق من الحساب
import 'signup_screen.dart'; // استيراد شاشة إنشاء حساب جديد
import '../widgets/primary_button.dart'; // استيراد الزر المخصص للتطبيق

// إنشاء شاشة تسجيل الدخول
class LoginScreen extends StatefulWidget {
  // اسم المسار المستخدم للوصول إلى شاشة تسجيل الدخول
  static const routeName = '/login';

  // المُنشئ الخاص بالشاشة
  const LoginScreen({super.key});

  // إنشاء الحالة التي تدير التغييرات في الشاشة
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// الكلاس المسؤول عن إدارة حالة شاشة تسجيل الدخول
class _LoginScreenState extends State<LoginScreen> {
  // مفتاح للتحقق من صحة بيانات النموذج
  final _formKey = GlobalKey<FormState>();

  // متحكم لتخزين البريد الإلكتروني الذي يدخله المستخدم
  final _emailController = TextEditingController();

  // متحكم لتخزين كلمة المرور التي يدخلها المستخدم
  final _passwordController = TextEditingController();

  // تحديد ما إذا كانت كلمة المرور مخفية
  bool _hidePassword = true;

  // تحرير الموارد المستخدمة عند إغلاق الشاشة
  @override
  void dispose() {
    // التخلص من متحكم البريد الإلكتروني
    _emailController.dispose();

    // التخلص من متحكم كلمة المرور
    _passwordController.dispose();

    // استدعاء دالة التنظيف الأساسية
    super.dispose();
  }

  // دالة تنفيذ عملية تسجيل الدخول
  void _login() {
    // التحقق من صحة الحقول والتوقف إذا كانت غير صحيحة
    if (!_formKey.currentState!.validate()) return;

    // نتحقق من بيانات الحساب التجريبي أو الحساب الذي أُنشئ في هذه الجلسة.
    if (!StudyPlannerState.instance.login(
      // إرسال البريد الإلكتروني للتحقق من الحساب
      _emailController.text,

      // إرسال كلمة المرور للتحقق من الحساب
      _passwordController.text,
    )) {
      // إذا كانت بيانات الدخول غير صحيحة، اعرض رسالة تنبيه
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          // نص رسالة الخطأ
          content: Text('Incorrect email or password.'),
        ),
      );

      // إيقاف تنفيذ الدالة إذا فشل تسجيل الدخول
      return;
    }

    // الانتقال إلى الشاشة الرئيسية وحذف الشاشات السابقة من سجل التنقل
    Navigator.pushNamedAndRemoveUntil(
      // تحديد سياق الشاشة الحالية
      context,

      // تحديد مسار الشاشة الرئيسية
      HomeScreen.routeName,

      // إزالة جميع المسارات السابقة
      (route) => false,
    );
  }

  // بناء واجهة شاشة تسجيل الدخول
  @override
  Widget build(BuildContext context) => Scaffold(
        // حماية المحتوى من التداخل مع مناطق النظام
        body: SafeArea(
          // وضع المحتوى في منتصف الشاشة
          child: Center(
            // السماح بتمرير المحتوى إذا كانت الشاشة صغيرة
            child: SingleChildScrollView(
              // تحديد المسافة الداخلية حول المحتوى
              padding: const EdgeInsets.all(28),

              // إنشاء نموذج تسجيل الدخول
              child: Form(
                // ربط النموذج بمفتاح التحقق
                key: _formKey,

                // ترتيب العناصر عموديًا
                child: Column(
                  // جعل العناصر تتمدد بعرض العمود
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  // العناصر التي تظهر في شاشة تسجيل الدخول
                  children: [
                    // دائرة تحتوي على أيقونة تدل على نجاح المهام
                    const CircleAvatar(
                      // تحديد حجم الدائرة
                      radius: 42,

                      // تحديد لون خلفية الدائرة
                      backgroundColor: AppColors.lightPurple,

                      // عرض الأيقونة داخل الدائرة
                      child: Icon(
                        Icons.check_circle,

                        // تحديد حجم الأيقونة
                        size: 48,

                        // تحديد لون الأيقونة
                        color: AppColors.purple,
                      ),
                    ),

                    // إضافة مسافة أسفل الأيقونة
                    const SizedBox(height: 28),

                    // عنوان ترحيبي للمستخدم
                    const Text(
                      'Welcome Back!',

                      // محاذاة النص إلى المنتصف
                      textAlign: TextAlign.center,

                      // تنسيق حجم الخط ووزنه
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // إضافة مسافة أسفل العنوان
                    const SizedBox(height: 8),

                    // نص يوضح أن المستخدم يستطيع متابعة خطة الدراسة
                    const Text(
                      'Log in to continue your study plan.',

                      // محاذاة النص إلى المنتصف
                      textAlign: TextAlign.center,

                      // تحديد لون النص
                      style: TextStyle(
                        color: AppColors.muted,
                      ),
                    ),

                    // إضافة مسافة قبل حقول تسجيل الدخول
                    const SizedBox(height: 32),

                    // عنوان حقل البريد الإلكتروني
                    const Text('Email Address'),

                    // إضافة مسافة قبل حقل البريد الإلكتروني
                    const SizedBox(height: 8),

                    // حقل إدخال البريد الإلكتروني
                    TextFormField(
                      // ربط الحقل بمتحكم البريد الإلكتروني
                      controller: _emailController,

                      // إظهار لوحة مفاتيح مناسبة لإدخال البريد الإلكتروني
                      keyboardType: TextInputType.emailAddress,

                      // إعداد شكل الحقل والنص الإرشادي والأيقونة
                      decoration: const InputDecoration(
                        // مثال يظهر داخل الحقل
                        hintText: 'you@example.com',

                        // أيقونة البريد الإلكتروني
                        prefixIcon: Icon(Icons.email_outlined),
                      ),

                      // التحقق من أن البريد الإلكتروني مكتوب بصيغة صحيحة
                      validator: (v) {
                        // الحصول على النص وإزالة المسافات الزائدة
                        final email = (v ?? '').trim();

                        // استخدام تعبير منتظم للتحقق من صيغة البريد الإلكتروني
                        return RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(email)
                            // عدم إظهار خطأ إذا كانت الصيغة صحيحة
                            ? null
                            // إظهار رسالة إذا كانت الصيغة غير صحيحة
                            : 'Enter a valid email address';
                      },
                    ),

                    // إضافة مسافة قبل حقل كلمة المرور
                    const SizedBox(height: 18),

                    // عنوان حقل كلمة المرور
                    const Text('Password'),

                    // إضافة مسافة قبل حقل كلمة المرور
                    const SizedBox(height: 8),

                    // حقل إدخال كلمة المرور
                    TextFormField(
                      // ربط الحقل بمتحكم كلمة المرور
                      controller: _passwordController,

                      // إخفاء كلمة المرور أو إظهارها حسب قيمة المتغير
                      obscureText: _hidePassword,

                      // إعداد شكل الحقل والأيقونات
                      decoration: InputDecoration(
                        // النص الإرشادي داخل الحقل
                        hintText: 'Enter your password',

                        // أيقونة القفل
                        prefixIcon: const Icon(Icons.lock_outline),

                        // زر إظهار كلمة المرور أو إخفائها
                        suffixIcon: IconButton(
                          // تغيير الأيقونة حسب حالة إخفاء كلمة المرور
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),

                          // تنفيذ هذا الجزء عند الضغط على الأيقونة
                          onPressed: () {
                            // عكس حالة إخفاء كلمة المرور وتحديث الواجهة
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                        ),
                      ),

                      // التحقق من أن كلمة المرور ليست فارغة
                      validator: (v) =>
                          (v == null || v.isEmpty)
                              // إظهار رسالة إذا لم يدخل المستخدم كلمة المرور
                              ? 'Enter your password'
                              // عدم إظهار خطأ إذا كانت كلمة المرور موجودة
                              : null,
                    ),

                    // وضع زر استعادة كلمة المرور بمحاذاة اليسار
                    Align(
                      alignment: Alignment.centerLeft,

                      // زر نسيت كلمة المرور
                      child: TextButton(
                        // عرض رسالة توضح أن الاستعادة غير متاحة في النسخة التجريبية
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              // نص الرسالة
                              content: Text(
                                'Password recovery is not available in this demo.',
                              ),
                            ),
                          );
                        },

                        // النص الظاهر على الزر
                        child: const Text('Forgot Password?'),
                      ),
                    ),

                    // إضافة مسافة قبل زر تسجيل الدخول
                    const SizedBox(height: 10),

                    // الزر المخصص لتنفيذ تسجيل الدخول
                    PrimaryButton(
                      // النص الظاهر على الزر
                      text: 'Log In',

                      // استدعاء دالة تسجيل الدخول عند الضغط
                      onPressed: _login,
                    ),

                    // إضافة مسافة قبل رابط إنشاء حساب
                    const SizedBox(height: 18),

                    // زر للانتقال إلى شاشة إنشاء حساب جديد
                    TextButton(
                      // فتح شاشة التسجيل باستخدام اسم المسار
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          SignupScreen.routeName,
                        );
                      },

                      // النص الظاهر على الزر
                      child: const Text(
                        'Don’t have an account? Sign Up',
                      ),
                    ),

                    // إضافة مسافة قبل بيانات الحساب التجريبي
                    const SizedBox(height: 8),

                    // عرض بيانات الحساب التجريبي لتسهيل تجربة التطبيق
                    const Text(
                      'Demo: student@example.com / study123',

                      // محاذاة بيانات الحساب إلى المنتصف
                      textAlign: TextAlign.center,

                      // تنسيق لون النص وحجمه
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
