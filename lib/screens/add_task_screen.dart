import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء واجهة المستخدم
import '../app_state.dart'; // استيراد ملف إدارة بيانات التطبيق والمهام
import '../widgets/primary_button.dart'; // استيراد الزر المخصص المستخدم في التطبيق

// إنشاء شاشة إضافة مهمة جديدة
class AddTaskScreen extends StatefulWidget {
  // تحديد اسم المسار المستخدم لفتح الشاشة
  static const routeName = '/add-task';

  // المُنشئ الخاص بالشاشة
  const AddTaskScreen({super.key});

  // إنشاء الحالة الخاصة بالشاشة
  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

// الكلاس الذي يدير التغييرات داخل شاشة إضافة المهمة
class _AddTaskScreenState extends State<AddTaskScreen> {
  // مفتاح للتحقق من صحة بيانات النموذج
  final _formKey = GlobalKey<FormState>();

  // متحكم للحصول على النص الذي يدخله المستخدم في اسم المهمة
  final _titleController = TextEditingController();

  // تحديد المادة الافتراضية للمهمة
  String _subject = 'Mathematics';

  // تحديد الأولوية الافتراضية للمهمة
  String _priority = 'Medium';

  // متغير لتخزين تاريخ تسليم المهمة، ويمكن أن يكون فارغًا
  DateTime? _dueDate;

  // تحرير الموارد المستخدمة عند إغلاق الشاشة
  @override
  void dispose() {
    // التخلص من متحكم اسم المهمة
    _titleController.dispose();

    // استدعاء دالة التنظيف الأساسية
    super.dispose();
  }

  // دالة لفتح نافذة اختيار تاريخ التسليم
  Future<void> _chooseDate() async {
    // الحصول على التاريخ والوقت الحاليين
    final now = DateTime.now();

    // عرض نافذة اختيار التاريخ
    final picked = await showDatePicker(
      // تحديد سياق الشاشة الحالية
      context: context,

      // استخدام التاريخ المحدد سابقًا أو تاريخ اليوم
      initialDate: _dueDate ?? now,

      // منع اختيار تاريخ قبل اليوم
      firstDate: DateTime(now.year, now.month, now.day),

      // السماح باختيار تاريخ خلال السنوات الثلاث القادمة
      lastDate: DateTime(now.year + 3),

      // النص الذي يظهر في نافذة اختيار التاريخ
      helpText: 'Choose task due date',
    );

    // التأكد من اختيار تاريخ وأن الشاشة ما زالت موجودة
    if (picked != null && mounted) {
      // تحديث تاريخ التسليم وإعادة بناء الواجهة
      setState(() => _dueDate = picked);
    }
  }

  // دالة لحفظ المهمة الجديدة
  void _saveTask() {
    // التحقق من صحة البيانات، والتوقف إذا كانت غير صحيحة
    if (!_formKey.currentState!.validate()) return;

    // إضافة المهمة إلى القائمة المشتركة
    StudyPlannerState.instance.addTask(
      // إنشاء كائن جديد يحتوي على بيانات المهمة
      StudyTask(
        // حفظ اسم المهمة بعد إزالة المسافات الزائدة
        title: _titleController.text.trim(),

        // حفظ المادة المختارة
        subject: _subject,

        // حفظ مستوى الأولوية المختار
        priority: _priority,

        // حفظ تاريخ التسليم، إذا تم اختياره
        dueDate: _dueDate,
      ),
    );

    // إغلاق شاشة إضافة المهمة والعودة إلى الشاشة السابقة
    Navigator.pop(context);

    // عرض رسالة تؤكد إضافة المهمة بنجاح
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task added successfully.'),
      ),
    );
  }

  // بناء واجهة شاشة إضافة المهمة
  @override
  Widget build(BuildContext context) => Scaffold(
        // شريط العنوان أعلى الشاشة
        appBar: AppBar(
          title: const Text('Add New Task'),
        ),

        // إنشاء نموذج لإدخال بيانات المهمة والتحقق منها
        body: Form(
          key: _formKey,

          // قائمة تسمح بالتمرير عند الحاجة
          child: ListView(
            padding: const EdgeInsets.all(24),

            // العناصر التي تظهر داخل النموذج
            children: [
              // عنوان حقل اسم المهمة
              const Text('Task Name'),

              const SizedBox(height: 8),

              // حقل إدخال اسم المهمة
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Example: Read Chapter 3',
                ),

                // التحقق من أن المستخدم أدخل اسمًا للمهمة
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a task name'
                    : null,
              ),

              const SizedBox(height: 20),

              // عنوان قائمة المواد
              const Text('Subject'),

              const SizedBox(height: 8),

              // قائمة منسدلة لاختيار المادة
              DropdownButtonFormField<String>(
            // تحديد المادة المختارة حالياً
            initialValue: _subject,

            // السماح للقائمة باستخدام العرض المفتوح
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'Mathematics',
                    child: Text('Mathematics'),
                  ),
                  DropdownMenuItem(
                    value: 'Media Studies',
                    child: Text('Media Studies'),
                  ),
                  DropdownMenuItem(
                    value: 'Software Engineering',
                    child: Text('Software Engineering'),
                  ),
                  DropdownMenuItem(
                    value: 'Communication',
                    child: Text('Communication'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _subject = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              // عنوان قائمة الأولوية
              const Text('Priority'),

              const SizedBox(height: 8),

              // قائمة منسدلة لاختيار أولوية المهمة
              DropdownButtonFormField<String>(
            // تحديد المادة المختارة حالياً
            initialValue: _subject,

            // السماح للقائمة باستخدام العرض المفتوح
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'Low',
                    child: Text('Low'),
                  ),
                  DropdownMenuItem(
                    value: 'Medium',
                    child: Text('Medium'),
                  ),
                  DropdownMenuItem(
                    value: 'High',
                    child: Text('High'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _priority = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              // زر لفتح نافذة اختيار تاريخ التسليم
              OutlinedButton.icon(
                onPressed: _chooseDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _dueDate == null
                      ? 'Choose Due Date (optional)'
                      : 'Due Date: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                ),
              ),

              // عرض خيار مسح التاريخ فقط إذا تم تحديد تاريخ
              if (_dueDate != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => setState(() => _dueDate = null),
                    child: const Text('Clear date'),
                  ),
                ),

              const SizedBox(height: 28),

              // الزر المخصص لحفظ المهمة
              PrimaryButton(
                text: 'Save Task',

                // تنفيذ دالة الحفظ عند الضغط على الزر
                onPressed: () {
                  _saveTask();
                },
              ),
            ],
          ),
        ),
      );
}
