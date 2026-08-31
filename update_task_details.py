import re

with open('lib/screens/task_details_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace header part
header_old = '''import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'submission_screen.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {'''

header_new = '''import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'submission_screen.dart';
import '../models/task_milestone.dart';
import '../services/api_service.dart';
import '../repositories/home_repository.dart';

class TaskDetailsScreen extends StatefulWidget {
  final int taskId;
  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late final HomeRepository _repository;
  bool _isLoading = true;
  String _errorMessage = '';
  TaskMilestone? _task;

  @override
  void initState() {
    super.initState();
    _repository = HomeRepository(ApiService());
    _loadTask();
  }

  Future<void> _loadTask() async {
    try {
      final task = await _repository.getMilestone(widget.taskId);
      setState(() {
        _task = task;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    const monthNames = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    return '${date.day.toString().padLeft(2, '0')} ${monthNames[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage.isNotEmpty || _task == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('حدث خطأ أثناء تحميل التفاصيل', style: TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              Text(_errorMessage),
              ElevatedButton(onPressed: _loadTask, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
    }

    final daysDiff = _task!.dueDate.difference(DateTime.now()).inDays;
    String statusText;
    Color statusColor;
    Color statusTextColor;

    if (_task!.isCompleted) {
      statusText = 'مكتمل';
      statusColor = AppColors.success.withOpacity(0.1);
      statusTextColor = AppColors.success;
    } else if (daysDiff < 0) {
      statusText = 'متأخر';
      statusColor = AppColors.warning.withOpacity(0.1);
      statusTextColor = AppColors.warning;
    } else if (daysDiff <= 3) {
      statusText = 'قريب';
      statusColor = AppColors.primary.withOpacity(0.1);
      statusTextColor = AppColors.primary;
    } else {
      statusText = 'قادم';
      statusColor = Colors.grey.shade200;
      statusTextColor = AppColors.textSecondary;
    }
'''
content = content.replace(header_old, header_new)

# Replace Title
content = re.sub(
    r"Text\(\s*'هيكلية النظام والمنهجية النهائية',\s*style: const TextStyle\(fontWeight: FontWeight\.bold,\s*fontSize: 18\),\s*\)",
    r"Text(\n                          _task?.title ?? 'بدون عنوان',\n                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),\n                        )",
    content
)

# Replace Due Date
content = re.sub(
    r"Text\(\s*'تاريخ الاستحقاق: 20 نوفمبر 2023',\s*style: const TextStyle\(color: AppColors.textSecondary, fontSize: 12\),\s*\)",
    r"Text(\n                        'تاريخ الاستحقاق: ${_formatDate(_task?.dueDate)}',\n                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),\n                      )",
    content
)

# Replace Status Badge
content = re.sub(
    r"color: AppColors\.primary\.withOpacity\(0\.1\)",
    r"color: statusColor",
    content
)
content = re.sub(
    r"Text\(\s*'قيد الانتظار',\s*style: TextStyle\(color: AppColors\.primary, fontWeight: FontWeight\.bold, fontSize: 12\),\s*\)",
    r"Text(\n                          statusText,\n                          style: TextStyle(color: statusTextColor, fontWeight: FontWeight.bold, fontSize: 12),\n                        )",
    content
)

with open('lib/screens/task_details_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)
print('Done!')
