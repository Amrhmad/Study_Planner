
import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء واجهة المستخدم
import '../main.dart'; // استيراد الملف الرئيسي للوصول إلى الألوان المستخدمة
import '../app_state.dart'; // استيراد بيانات التطبيق وإدارة الاختبارات
import '../widgets/app_bottom_nav.dart'; // استيراد شريط التنقل السفلي

// إنشاء شاشة الاختبارات القادمة
class ExamsScreen extends StatelessWidget {
  // اسم المسار المستخدم للوصول إلى الشاشة
  static const routeName = '/exams';

  // المُنشئ الخاص بالشاشة
  const ExamsScreen({super.key});

  // دالة لإضافة اختبار جديد
  Future<void> _addExam(BuildContext context) async {
    // متحكم لتخزين اسم المادة التي يدخلها المستخدم
    final subject = TextEditingController();

    // متغير لتخزين تاريخ الاختبار، ويمكن أن يكون فارغًا
    DateTime? date;

    // مفتاح للتحقق من صحة النموذج
    final formKey = GlobalKey<FormState>();

    // عرض نافذة منبثقة لإضافة الاختبار وانتظار النتيجة
    final result = await showDialog<bool>(
      // تحديد سياق الشاشة الحالية
      context: context,

      // بناء محتوى النافذة المنبثقة
      builder: (dialogContext) => StatefulBuilder(
        // السماح بتحديث محتوى النافذة عند تغيير البيانات
        builder: (context, setDialogState) => AlertDialog(
          // عنوان النافذة
          title: const Text('Add Exam'),

          // محتوى النافذة
          content: Form(
            // ربط النموذج بمفتاح التحقق
            key: formKey,

            // ترتيب حقول الإدخال عموديًا
            child: Column(
              // جعل ارتفاع العمود مناسبًا لمحتواه
              mainAxisSize: MainAxisSize.min,

              // العناصر الموجودة داخل النافذة
              children: [
                // حقل إدخال اسم المادة
                TextFormField(
                  // ربط الحقل بالمتحكم لتخزين النص
                  controller: subject,

                  // تحديد النص الظاهر داخل الحقل
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                  ),

                  // التحقق من أن اسم المادة غير فارغ
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          // إظهار رسالة إذا لم يُدخل المستخدم اسم المادة
                          ? 'Enter a subject'
                          // عدم إظهار خطأ إذا كانت البيانات صحيحة
                          : null,
                ),

                // إضافة مسافة بين الحقول
                const SizedBox(height: 12),

                // زر لفتح نافذة اختيار تاريخ الاختبار
                OutlinedButton.icon(
                  // تنفيذ هذا الجزء عند الضغط على الزر
                  onPressed: () async {
                    // الحصول على التاريخ الحالي
                    final now = DateTime.now();

                    // عرض نافذة اختيار التاريخ
                    final picked = await showDatePicker(
                      // تحديد سياق النافذة الحالية
                      context: context,

                      // استخدام التاريخ المحدد سابقًا أو تاريخ اليوم
                      initialDate: date ?? now,

                      // منع اختيار تاريخ قبل اليوم
                      firstDate: DateTime(
                        now.year,
                        now.month,
                        now.day,
                      ),

                      // السماح باختيار تاريخ خلال السنوات الخمس القادمة
                      lastDate: DateTime(now.year + 5),
                    );

                    // التأكد من أن المستخدم اختار تاريخًا
                    if (picked != null) {
                      // حفظ التاريخ وتحديث محتوى النافذة
                      setDialogState(() => date = picked);
                    }
                  },

                  // عرض أيقونة التقويم
                  icon: const Icon(Icons.calendar_month),

                  // تغيير نص الزر حسب اختيار التاريخ
                  label: Text(
                    // عرض النص الافتراضي إذا لم يُحدد تاريخ
                    date == null
                        ? 'Choose exam date'
                        // عرض التاريخ الذي اختاره المستخدم
                        : '${date!.day}/${date!.month}/${date!.year}',
                  ),
                ),
              ],
            ),
          ),

          // الأزرار الموجودة أسفل النافذة
          actions: [
            // زر إلغاء إضافة الاختبار
            TextButton(
              // إغلاق النافذة وإرجاع false
              onPressed: () => Navigator.pop(dialogContext, false),

              // النص الظاهر على الزر
              child: const Text('Cancel'),
            ),

            // زر تأكيد إضافة الاختبار
            FilledButton(
              // التحقق من البيانات عند الضغط
              onPressed: () {
                // التأكد من صحة اسم المادة ومن اختيار تاريخ
                if (formKey.currentState!.validate() && date != null) {
                  // إغلاق النافذة وإرجاع true عند نجاح التحقق
                  Navigator.pop(dialogContext, true);
                }
              },

              // النص الظاهر على الزر
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    // إذا تم تأكيد الإضافة وكان التاريخ موجودًا
    if (result == true && date != null) {
      // إضافة الاختبار إلى بيانات التطبيق المشتركة
      StudyPlannerState.instance.addExam(
        // إنشاء كائن جديد يحتوي على بيانات الاختبار
        StudyExam(
          // حفظ اسم المادة بعد إزالة المسافات الزائدة
          subject: subject.text.trim(),

          // حفظ تاريخ الاختبار
          date: date!,
        ),
      );
    }

    // إذا تم التأكيد دون وجود تاريخ، اعرض رسالة تنبيه
    if (result == true && date == null && context.mounted) {
      // عرض رسالة للمستخدم أسفل الشاشة
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          // نص رسالة التنبيه
          content: Text('Please choose an exam date.'),
        ),
      );
    }

    // التخلص من متحكم اسم المادة بعد الانتهاء
    subject.dispose();
  }

  // بناء واجهة شاشة الاختبارات
  @override
  Widget build(BuildContext context) {
    // الحصول على النسخة المشتركة من بيانات التطبيق
    final data = StudyPlannerState.instance;

    // إعادة بناء الواجهة عند حدوث تغيير في بيانات الاختبارات
    return AnimatedBuilder(
      // تحديد مصدر البيانات الذي نراقب تغييراته
      animation: data,

      // بناء محتوى الشاشة عند تغير البيانات
      builder: (context, _) {
        // نسخ قائمة الاختبارات وترتيبها حسب التاريخ من الأقدم إلى الأحدث
        final exams = [...data.exams]
          ..sort((a, b) => a.date.compareTo(b.date));

        // إنشاء قائمة بالاختبارات التي لم يمر موعدها
        final upcoming = exams
            .where(
              // استبعاد الاختبارات التي مضى تاريخها بأكثر من يوم
              (exam) => !exam.date.isBefore(
                DateTime.now().subtract(const Duration(days: 1)),
              ),
            )
            .toList();

        // تحديد الاختبار القادم، أو null إذا لم توجد اختبارات قادمة
        final StudyExam? next =
            upcoming.isEmpty ? null : upcoming.first;

        // بناء الهيكل الرئيسي للشاشة
        return Scaffold(
          // شريط العنوان أعلى الشاشة
          appBar: AppBar(
            // عنوان الشاشة
            title: const Text('Upcoming Exams'),
          ),

          // قائمة قابلة للتمرير تحتوي على محتوى الشاشة
          body: ListView(
            // إضافة مسافة داخلية حول المحتوى
            padding: const EdgeInsets.all(20),

            // عناصر الشاشة
            children: [
              // عرض بطاقة الاختبار القادم إذا كان موجودًا
              if (next != null)
                Container(
                  // إضافة مساحة داخلية داخل البطاقة
                  padding: const EdgeInsets.all(20),

                  // تنسيق خلفية البطاقة وحوافها
                  decoration: BoxDecoration(
                    // تحديد لون البطاقة البنفسجي
                    color: AppColors.purple,

                    // جعل زوايا البطاقة دائرية
                    borderRadius: BorderRadius.circular(18),
                  ),

                  // ترتيب معلومات الاختبار عموديًا
                  child: Column(
                    // محاذاة المحتوى إلى اليسار
                    crossAxisAlignment: CrossAxisAlignment.start,

                    // عناصر بطاقة الاختبار القادم
                    children: [
                      // عنوان البطاقة
                      const Text(
                        'Next Exam',

                        // تحديد لون النص بالأبيض
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),

                      // إضافة مسافة بعد العنوان
                      const SizedBox(height: 10),

                      // عرض اسم مادة الاختبار القادم
                      Text(
                        next.subject,

                        // تنسيق اسم المادة
                        style: const TextStyle(
                          // جعل لون النص أبيض
                          color: Colors.white,

                          // تكبير حجم الخط
                          fontSize: 22,

                          // جعل الخط عريضًا
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // إضافة مسافة بعد اسم المادة
                      const SizedBox(height: 8),

                      // عرض تاريخ الاختبار القادم
                      Text(
                        '${next.date.day}/${next.date.month}/${next.date.year}',

                        // تحديد لون التاريخ بالأبيض
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),

                      // إضافة مسافة قبل عرض الوقت المتبقي
                      const SizedBox(height: 12),

                      // عرض ما إذا كان الاختبار اليوم أو عدد الأيام المتبقية
                      Text(
                        // إذا كان الفرق بالأيام صفرًا أو أقل، اعرض Today
                        next.date.difference(DateTime.now()).inDays <= 0
                            ? 'Today'
                            // وإلا اعرض عدد الأيام المتبقية
                            : '${next.date.difference(DateTime.now()).inDays} days left',

                        // تحديد لون النص بالأبيض
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              // إذا لم توجد اختبارات قادمة، اعرض هذه الرسالة
              else
                const Text(
                  'No upcoming exams. Add an exam to get started.',
                ),

              // إضافة مسافة قبل قائمة جميع الاختبارات
              const SizedBox(height: 24),

              // عنوان قسم جميع الاختبارات
              const Text(
                'All Exams',

                // تنسيق عنوان القسم
                style: TextStyle(
                  // تحديد حجم الخط
                  fontSize: 18,

                  // جعل الخط عريضًا
                  fontWeight: FontWeight.bold,
                ),
              ),

              // إضافة مسافة قبل بطاقات الاختبارات
              const SizedBox(height: 12),

              // المرور على جميع الاختبارات وعرض كل اختبار في بطاقة
              ...exams.map(
                (exam) => Card(
                  // إزالة الظل من البطاقة
                  elevation: 0,

                  // تحديد لون خلفية البطاقة
                  color: const Color(0xFFFAFAFF),

                  // إضافة مسافة أسفل كل بطاقة
                  margin: const EdgeInsets.only(bottom: 10),

                  // ترتيب معلومات الاختبار داخل البطاقة
                  child: ListTile(
                    // أيقونة المدرسة بجانب بيانات الاختبار
                    leading: const CircleAvatar(
                      // لون خلفية الدائرة
                      backgroundColor: AppColors.lightPurple,

                      // الأيقونة داخل الدائرة
                      child: Icon(
                        Icons.school,

                        // تحديد لون الأيقونة
                        color: AppColors.purple,
                      ),
                    ),

                    // عرض اسم مادة الاختبار
                    title: Text(exam.subject),

                    // عرض تاريخ الاختبار
                    subtitle: Text(
                      '${exam.date.day}/${exam.date.month}/${exam.date.year}',
                    ),
                  ),
                ),
              ),

              // زر لفتح نافذة إضافة اختبار جديد
              OutlinedButton.icon(
                // استدعاء دالة إضافة الاختبار عند الضغط
                onPressed: () => _addExam(context),

                // عرض أيقونة الإضافة
                icon: const Icon(Icons.add),

                // النص الظاهر على الزر
                label: const Text('Add Exam'),
              ),
            ],
          ),

          // عرض شريط التنقل السفلي
          bottomNavigationBar: const AppBottomNav(
            // تحديد أن عنصر الاختبارات هو المحدد في شريط التنقل
            selectedIndex: 2,
          ),
        );
      },
    );
  }
}
