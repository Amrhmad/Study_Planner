
import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء واجهة المستخدم
import '../main.dart'; // استيراد الملف الرئيسي للوصول إلى الألوان
import '../app_state.dart'; // استيراد بيانات التطبيق والمهام
import '../widgets/app_bottom_nav.dart'; // استيراد شريط التنقل السفلي

// إنشاء الشاشة الرئيسية للتطبيق
class HomeScreen extends StatelessWidget {
  // اسم المسار المستخدم لفتح الشاشة الرئيسية
  static const routeName = '/home';

  // المُنشئ الخاص بالشاشة
  const HomeScreen({super.key});

  // الدالة المسؤولة عن بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    // الحصول على النسخة المشتركة من بيانات التطبيق
    final data = StudyPlannerState.instance;

    // إعادة بناء الواجهة تلقائيًا عند تغير البيانات
    return AnimatedBuilder(
      // تحديد البيانات التي نراقب تغييراتها
      animation: data,

      // بناء محتوى الشاشة عند تغير البيانات
      builder: (context, _) => Scaffold(
        // التأكد من عدم تداخل المحتوى مع شريط الحالة أو مناطق النظام
        body: SafeArea(
          // إنشاء قائمة قابلة للتمرير
          child: ListView(
            // تحديد المسافة الداخلية حول المحتوى
            padding: const EdgeInsets.all(24),

            // العناصر الموجودة في الشاشة الرئيسية
            children: [
              // صف يحتوي على رسالة الترحيب والصورة الرمزية
              Row(
                children: [
                  // السماح لقسم الترحيب باستخدام المساحة المتبقية
                  Expanded(
                    // ترتيب رسائل الترحيب عموديًا
                    child: Column(
                      // محاذاة النصوص إلى اليسار
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // عرض اسم المستخدم في رسالة الترحيب
                        Text(
                          'Welcome, ${data.currentName}',

                          // تنسيق لون نص الترحيب
                          style: const TextStyle(
                            color: AppColors.muted,
                          ),
                        ),

                        // إضافة مسافة بين رسالتي الترحيب
                        const SizedBox(height: 8),

                        // عرض رسالة تشجيعية للمستخدم
                        const Text(
                          'Ready to study?',

                          // تنسيق الرسالة من حيث الحجم والوزن واللون
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // إنشاء دائرة تعرض الحرف الأول من اسم المستخدم
                  CircleAvatar(
                    // تحديد لون خلفية الدائرة
                    backgroundColor: AppColors.purple,

                    // عرض الحرف داخل الدائرة
                    child: Text(
                      // إذا كان الاسم فارغًا، اعرض S، وإلا اعرض أول حرف كبيرًا
                      data.currentName.isEmpty
                          ? 'S'
                          : data.currentName[0].toUpperCase(),

                      // جعل لون الحرف أبيض
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              // إضافة مسافة بعد قسم الترحيب
              const SizedBox(height: 28),

              // عنوان قسم ملخص اليوم
              const Text(
                'Today’s Overview',

                // تنسيق عنوان القسم
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // إضافة مسافة قبل بطاقة تقدم المهام
              const SizedBox(height: 12),

              // إنشاء بطاقة تعرض نسبة إنجاز المهام
              Container(
                // إضافة مساحة داخلية داخل البطاقة
                padding: const EdgeInsets.all(20),

                // تنسيق خلفية البطاقة وحوافها
                decoration: BoxDecoration(
                  // تحديد لون خلفية البطاقة
                  color: AppColors.purple,

                  // جعل زوايا البطاقة دائرية
                  borderRadius: BorderRadius.circular(18),
                ),

                // ترتيب معلومات التقدم عموديًا
                child: Column(
                  // محاذاة المحتوى إلى اليسار
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // عنوان بطاقة التقدم
                    const Text(
                      'Task Progress',

                      // جعل لون النص أبيض
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),

                    // إضافة مسافة بعد العنوان
                    const SizedBox(height: 10),

                    // حساب نسبة الإنجاز وتحويلها إلى نسبة مئوية صحيحة
                    Text(
                      '${(data.progress * 100).round()}%',

                      // تنسيق النسبة المئوية
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // إضافة مسافة بعد نسبة الإنجاز
                    const SizedBox(height: 8),

                    // عرض عدد المهام المكتملة من إجمالي المهام
                    Text(
                      '${data.completedTasks} of ${data.tasks.length} tasks completed',

                      // جعل لون النص أبيض
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),

                    // إضافة مسافة قبل شريط التقدم
                    const SizedBox(height: 12),

                    // جعل زوايا شريط التقدم دائرية
                    ClipRRect(
                      // تحديد مقدار استدارة الزوايا
                      borderRadius: BorderRadius.circular(8),

                      // إنشاء شريط يوضح نسبة إنجاز المهام
                      child: LinearProgressIndicator(
                        // تحديد قيمة التقدم من 0 إلى 1
                        value: data.progress,

                        // تحديد ارتفاع شريط التقدم
                        minHeight: 8,

                        // تحديد لون خلفية الجزء غير المكتمل
                        backgroundColor: Colors.white24,

                        // تحديد لون الجزء المكتمل باللون الأبيض
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // إضافة مسافة قبل قسم مهام اليوم
              const SizedBox(height: 26),

              // صف يحتوي على عنوان المهام وزر عرض الكل
              Row(
                // وضع العنوان في جهة والزر في الجهة المقابلة
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // عنوان قسم مهام اليوم
                  const Text(
                    'Today’s Tasks',

                    // تنسيق عنوان القسم
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // زر للانتقال إلى شاشة جميع المهام
                  TextButton(
                    // فتح شاشة المهام عند الضغط على الزر
                    onPressed: () {
                      Navigator.pushNamed(context, '/tasks');
                    },

                    // النص الظاهر على الزر
                    child: const Text('View All'),
                  ),
                ],
              ),

              // إذا لم توجد مهام، اعرض رسالة للمستخدم
              if (data.tasks.isEmpty)
                const Text('No tasks yet. Add your first task.'),

              // عرض أول ثلاث مهام فقط في الشاشة الرئيسية
              ...data.tasks.take(3).map(
                // تحويل كل مهمة إلى بطاقة مستقلة
                (task) => Card(
                  // تحديد لون خلفية البطاقة
                  color: const Color(0xFFFAFAFF),

                  // إزالة الظل من البطاقة
                  elevation: 0,

                  // إضافة مسافة أسفل كل بطاقة
                  margin: const EdgeInsets.only(bottom: 10),

                  // إنشاء عنصر يحتوي على مربع اختيار وبيانات المهمة
                  child: CheckboxListTile(
                    // تحديد حالة مربع الاختيار حسب حالة المهمة
                    value: task.done,

                    // تحديد لون مربع الاختيار عند تحديده
                    activeColor: AppColors.purple,

                    // عرض اسم المهمة
                    title: Text(
                      task.title,

                      // تغيير شكل اسم المهمة حسب حالة الإنجاز
                      style: TextStyle(
                        // وضع خط على الاسم إذا اكتملت المهمة
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            // عدم وضع خط إذا لم تكتمل المهمة
                            : null,
                      ),
                    ),

                    // عرض اسم المادة المرتبطة بالمهمة
                    subtitle: Text(task.subject),

                    // تنفيذ هذا الجزء عند تغيير حالة مربع الاختيار
                    onChanged: (value) {
                      // تحديث حالة المهمة في بيانات التطبيق المشتركة
                      // استخدام false إذا كانت القيمة null
                      data.toggleTask(task, value ?? false);
                    },
                  ),
                ),
              ),

              // إضافة مسافة قبل زر إضافة مهمة جديدة
              const SizedBox(height: 16),

              // إنشاء زر يحتوي على أيقونة الإضافة ونص
              OutlinedButton.icon(
                // الانتقال إلى شاشة إضافة مهمة عند الضغط
                onPressed: () {
                  Navigator.pushNamed(context, '/add-task');
                },

                // أيقونة علامة الإضافة
                icon: const Icon(Icons.add),

                // النص الظاهر على الزر
                label: const Text('Add New Task'),
              ),
            ],
          ),
        ),

        // عرض شريط التنقل السفلي وتحديد الشاشة الرئيسية
        bottomNavigationBar: const AppBottomNav(
          selectedIndex: 0,
        ),
      ),
    );
  }
}
