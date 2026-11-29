
import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء الواجهات
import '../main.dart'; // استيراد الملف الرئيسي للوصول إلى الألوان
import '../app_state.dart'; // استيراد بيانات التطبيق وإدارة الحسابات
import 'login_screen.dart'; // استيراد شاشة تسجيل الدخول
import '../widgets/primary_button.dart'; // استيراد الزر المخصص للتطبيق

// إنشاء شاشة إنشاء حساب جديد
class SignupScreen extends StatefulWidget {
  // اسم المسار المستخدم للوصول إلى شاشة التسجيل
  static const routeName = '/signup';

  // المُنشئ الخاص بالشاشة
  const SignupScreen({super.key});

  // إنشاء الحالة التي تدير التغييرات في الشاشة
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

// الكلاس المسؤول عن إدارة حالة شاشة التسجيل
class _SignupScreenState extends State<SignupScreen> {
  // مفتاح للتحقق من صحة بيانات النموذج
  final _formKey = GlobalKey<FormState>();

  // متحكم لتخزين الاسم الكامل للمستخدم
  final _nameController = TextEditingController();

  // متحكم لتخزين البريد الإلكتروني
  final _emailController = TextEditingController();

  // متحكم لتخزين كلمة المرور
  final _passwordController = TextEditingController();

  // متحكم لتخزين كلمة المرور عند تأكيدها
  final _confirmController = TextEditingController();

  // تحرير الموارد المستخدمة عند إغلاق الشاشة
  @override
  void dispose() {
    // التخلص من متحكم الاسم
    _nameController.dispose();

    // التخلص من متحكم البريد الإلكتروني
    _emailController.dispose();

    // التخلص من متحكم كلمة المرور
    _passwordController.dispose();

    // التخلص من متحكم تأكيد كلمة المرور
    _confirmController.dispose();

    // استدعاء دالة التنظيف الأساسية
    super.dispose();
  }

  // دالة إنشاء حساب جديد
  void _createAccount() {
    // التحقق من صحة جميع الحقول والتوقف إذا كانت غير صحيحة
    if (!_formKey.currentState!.validate()) return;

    // نحفظ الحساب في الذاكرة حتى يمكن تسجيل الدخول به خلال تشغيل التطبيق.
    final created = StudyPlannerState.instance.createAccount(
      // إرسال اسم المستخدم
      _nameController.text,

      // إرسال البريد الإلكتروني
      _emailController.text,

      // إرسال كلمة المرور
      _passwordController.text,
    );

    // التحقق مما إذا فشلت عملية إنشاء الحساب
    if (!created) {
      // عرض رسالة إذا كان البريد الإلكتروني مسجلًا مسبقًا
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          // نص رسالة الخطأ
          content: Text('This email is already registered.'),
        ),
      );

      // إيقاف تنفيذ الدالة عند فشل إنشاء الحساب
      return;
    }

    // عرض رسالة تؤكد نجاح إنشاء الحساب
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        // نص رسالة النجاح
        content: Text('Account created. You can log in now.'),
      ),
    );

    // الانتقال إلى شاشة تسجيل الدخول وإزالة الشاشات السابقة
    Navigator.pushNamedAndRemoveUntil(
      // تحديد سياق الشاشة الحالية
      context,

      // تحديد مسار شاشة تسجيل الدخول
      LoginScreen.routeName,

      // إزالة جميع المسارات السابقة من سجل التنقل
      (route) => false,
    );
  }

  // بناء واجهة شاشة إنشاء الحساب
  @override
  Widget build(BuildContext context) => Scaffold(
        // شريط العنوان أعلى الشاشة
        appBar: AppBar(
          // عنوان الشاشة
          title: const Text('Create Account'),

          // زر الرجوع الموجود في بداية شريط العنوان
          leading: IconButton(
            // أيقونة الرجوع
            icon: const Icon(Icons.arrow_back),

            // العودة إلى الشاشة السابقة عند الضغط
            onPressed: () => Navigator.pop(context),
          ),
        ),

        // إنشاء نموذج لإدخال بيانات الحساب والتحقق منها
        body: Form(
          // ربط النموذج بمفتاح التحقق
          key: _formKey,

          // قائمة قابلة للتمرير عند الحاجة
          child: ListView(
            // تحديد المسافة الداخلية حول المحتوى
            padding: const EdgeInsets.all(24),

            // العناصر التي تظهر داخل شاشة التسجيل
            children: [
              // عنوان يشجع المستخدم على تنظيم دراسته
              const Text(
                'Start organizing your studies',

                // تنسيق حجم الخط ووزنه
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // إضافة مسافة أسفل العنوان
              const SizedBox(height: 8),

              // نص يوضح ضرورة إنشاء حساب جديد
              const Text(
                'Create a new account to continue.',

                // تحديد لون النص
                style: TextStyle(
                  color: AppColors.muted,
                ),
              ),

              // إضافة مسافة قبل حقول التسجيل
              const SizedBox(height: 24),

              // عنوان حقل الاسم الكامل
              const Text('Full Name'),

              // إضافة مسافة قبل حقل الاسم
              const SizedBox(height: 8),

              // حقل إدخال الاسم الكامل
              TextFormField(
                // ربط الحقل بمتحكم الاسم
                controller: _nameController,

                // جعل الحروف الأولى من الكلمات كبيرة تلقائيًا
                textCapitalization: TextCapitalization.words,

                // إعداد شكل الحقل والنص الإرشادي
                decoration: const InputDecoration(
                  // مثال يظهر داخل الحقل
                  hintText: 'Your full name',
                ),

                // التحقق من أن الاسم يحتوي على حرفين على الأقل
                validator: (v) =>
                    (v == null || v.trim().length < 2)
                        // عرض رسالة إذا كان الاسم فارغًا أو قصيرًا
                        ? 'Enter your name'
                        // عدم عرض خطأ إذا كان الاسم صحيحًا
                        : null,
              ),

              // إضافة مسافة قبل حقل البريد الإلكتروني
              const SizedBox(height: 16),

              // عنوان حقل البريد الإلكتروني
              const Text('Email Address'),

              // إضافة مسافة قبل حقل البريد الإلكتروني
              const SizedBox(height: 8),

              // حقل إدخال البريد الإلكتروني
              TextFormField(
                // ربط الحقل بمتحكم البريد الإلكتروني
                controller: _emailController,

                // عرض لوحة مفاتيح مناسبة للبريد الإلكتروني
                keyboardType: TextInputType.emailAddress,

                // إعداد شكل الحقل والنص الإرشادي
                decoration: const InputDecoration(
                  // مثال على البريد الإلكتروني
                  hintText: 'you@example.com',
                ),

                // التحقق من صحة صيغة البريد الإلكتروني
                validator: (v) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            // فحص البريد بعد إزالة المسافات الزائدة
                            .hasMatch((v ?? '').trim())
                        // عدم عرض خطأ إذا كانت الصيغة صحيحة
                        ? null
                        // عرض رسالة إذا كانت الصيغة غير صحيحة
                        : 'Enter a valid email address',
              ),

              // إضافة مسافة قبل حقل كلمة المرور
              const SizedBox(height: 16),

              // عنوان حقل كلمة المرور
              const Text('Password'),

              // إضافة مسافة قبل حقل كلمة المرور
              const SizedBox(height: 8),

              // حقل إدخال كلمة المرور
              TextFormField(
                // ربط الحقل بمتحكم كلمة المرور
                controller: _passwordController,

                // إخفاء الأحرف أثناء كتابة كلمة المرور
                obscureText: true,

                // إعداد شكل الحقل والنص الإرشادي
                decoration: const InputDecoration(
                  // توضيح الحد الأدنى لطول كلمة المرور
                  hintText: 'At least 6 characters',
                ),

                // التحقق من أن كلمة المرور تحتوي على 6 أحرف على الأقل
                validator: (v) =>
                    (v == null || v.length < 6)
                        // عرض رسالة إذا كانت كلمة المرور قصيرة
                        ? 'Password must be at least 6 characters'
                        // عدم عرض خطأ إذا كان طولها مناسبًا
                        : null,
              ),

              // إضافة مسافة قبل حقل تأكيد كلمة المرور
              const SizedBox(height: 16),

              // عنوان حقل تأكيد كلمة المرور
              const Text('Confirm Password'),

              // إضافة مسافة قبل حقل تأكيد كلمة المرور
              const SizedBox(height: 8),

              // حقل إعادة كتابة كلمة المرور للتأكد منها
              TextFormField(
                // ربط الحقل بمتحكم تأكيد كلمة المرور
                controller: _confirmController,

                // إخفاء الأحرف أثناء الكتابة
                obscureText: true,

                // إعداد شكل الحقل والنص الإرشادي
                decoration: const InputDecoration(
                  // توجيه المستخدم لإعادة إدخال كلمة المرور
                  hintText: 'Re-enter your password',
                ),

                // مقارنة كلمة المرور المؤكدة بكلمة المرور الأصلية
                validator: (v) =>
                    v != _passwordController.text
                        // عرض رسالة إذا لم تتطابق كلمتا المرور
                        ? 'Passwords do not match'
                        // عدم عرض خطأ إذا تطابقتا
                        : null,
              ),

              // إضافة مسافة قبل زر إنشاء الحساب
              const SizedBox(height: 26),

              // الزر المخصص لإنشاء الحساب
              PrimaryButton(
                // النص الظاهر على الزر
                text: 'Create Account',

                // استدعاء دالة إنشاء الحساب عند الضغط
                onPressed: _createAccount,
              ),

              // إضافة مسافة قبل رابط تسجيل الدخول
              const SizedBox(height: 12),

              // زر للمستخدم الذي لديه حساب مسبقًا
              TextButton(
                // الانتقال إلى شاشة تسجيل الدخول
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    LoginScreen.routeName,
                  );
                },

                // النص الظاهر على الزر
                child: const Text(
                  'Already have an account? Log In',
                ),
              ),
            ],
          ),
        ),
      );
}
