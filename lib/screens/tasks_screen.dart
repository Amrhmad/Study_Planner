
import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء الواجهات
import '../main.dart'; // استيراد الملف الرئيسي للوصول إلى AppColors
import '../app_state.dart'; // استيراد بيانات المهام وإدارة حالتها
import '../widgets/app_bottom_nav.dart'; // استيراد شريط التنقل السفلي

// إنشاء كلاس شاشة المهام
class TasksScreen extends StatelessWidget {
  // اسم المسار المستخدم للوصول إلى شاشة المهام
  static const routeName = '/tasks';

  // المُنشئ الخاص بالشاشة
  const TasksScreen({super.key});

  // الدالة المسؤولة عن بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    // الحصول على النسخة المشتركة من بيانات التطبيق
    final data = StudyPlannerState.instance;

    // إعادة بناء الواجهة عندما تتغير بيانات المهام
    return AnimatedBuilder(
      // تحديد مصدر البيانات الذي نستمع إلى تغييراته
      animation: data,

      // بناء الشاشة عند حدوث تغيير في البيانات
      builder: (context, _) => Scaffold(
        // شريط العنوان الموجود أعلى الشاشة
        appBar: AppBar(
          // عنوان الشاشة
          title: const Text('My Tasks'),
        ),

        // محتوى الشاشة الرئيسي
        body: ListView(
          // إضافة مسافة داخلية حول عناصر القائمة
          padding: const EdgeInsets.all(20),

          // جميع العناصر التي تظهر داخل الشاشة
          children: [
            // عرض عدد المهام المكتملة من إجمالي المهام
            Text(
              '${data.completedTasks} of ${data.tasks.length} tasks completed',

              // تحديد لون النص
              style: const TextStyle(
                color: AppColors.muted,
              ),
            ),

            // إضافة مسافة عمودية مقدارها 12
            const SizedBox(height: 12),

            // شريط يوضح نسبة إنجاز المهام
            LinearProgressIndicator(
              // قيمة التقدم من 0 إلى 1
              value: data.progress,

              // ارتفاع شريط التقدم
              minHeight: 7,

              // جعل زوايا شريط التقدم دائرية
              borderRadius: BorderRadius.circular(8),
            ),

            // إضافة مسافة أسفل شريط التقدم
            const SizedBox(height: 16),

            // إذا لم توجد مهام، اعرض الرسالة التالية
            if (data.tasks.isEmpty)
              const Padding(
                // تحديد المسافة حول الرسالة
                padding: EdgeInsets.all(24),

                // النص الذي يظهر عندما تكون القائمة فارغة
                child: Text(
                  'No tasks yet. Add your first task.',
                ),
              ),

            // المرور على جميع المهام وتحويل كل مهمة إلى بطاقة
            ...data.tasks.map(
              (task) => Card(
                // إزالة الظل من البطاقة
                elevation: 0,

                // تحديد لون خلفية البطاقة
                color: const Color(0xFFFAFAFF),

                // عنصر يجمع مربع الاختيار وعنوان المهمة وتفاصيلها
                child: CheckboxListTile(
                  // لون مربع الاختيار عند تحديده
                  activeColor: AppColors.purple,

                  // تحديد حالة مربع الاختيار حسب حالة المهمة
                  value: task.done,

                  // عرض اسم المهمة
                  title: Text(
                    task.title,

                    // تغيير شكل النص حسب حالة المهمة
                    style: TextStyle(
                      // إذا اكتملت المهمة، ضع خطًا على اسمها
                      decoration: task.done
                          ? TextDecoration.lineThrough
                          // إذا لم تكتمل المهمة، لا تضع خطًا
                          : null,
                    ),
                  ),

                  // عرض المادة والأولوية وتاريخ التسليم إن وجد
                  subtitle: Text(
                    '${task.subject} • ${task.priority}'
                    '${task.dueDate == null ? '' : ' • Due ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}'}',
                  ),

                  // تنفيذ هذا الجزء عند تغيير مربع الاختيار
                  onChanged: (value) {
                    // تحديث حالة المهمة في بيانات التطبيق
                    // إذا كانت القيمة null، نستخدم false
                    data.toggleTask(task, value ?? false);
                  },
                ),
              ),
            ),

            // إضافة مسافة قبل زر إضافة المهمة
            const SizedBox(height: 12),

            // زر لفتح شاشة إضافة مهمة جديدة
            FilledButton.icon(
              // تنفيذ التنقل عند الضغط على الزر
              onPressed: () {
                // فتح الشاشة باستخدام اسم المسار
                Navigator.pushNamed(context, '/add-task');
              },

              // عرض أيقونة علامة الإضافة
              icon: const Icon(Icons.add),

              // النص الظاهر داخل الزر
              label: const Text('Add Task'),
            ),
          ],
        ),

        // عرض شريط التنقل أسفل الشاشة
        bottomNavigationBar: const AppBottomNav(
          // تحديد أن شاشة المهام هي العنصر المحدد
          selectedIndex: 1,
        ),
      ),
    );
  }
}
