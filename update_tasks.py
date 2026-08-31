import re

with open('lib/screens/tasks_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

header_import = '''import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'task_details_screen.dart';
import '../models/task_milestone.dart';
import '../services/api_service.dart';
import '../repositories/home_repository.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final HomeRepository _homeRepository;
  bool _isLoading = true;
  String _errorMessage = '';
  List<TaskMilestone> _tasks = [];

  @override
  void initState() {
    super.initState();
    _homeRepository = HomeRepository(ApiService());
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _homeRepository.getMilestones();
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    const monthNames = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    return '${date.day.toString().padLeft(2, '0')} ${monthNames[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('حدث خطأ أثناء تحميل المهام', style: TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              Text(_errorMessage),
              ElevatedButton(onPressed: _loadTasks, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
    }

'''

content = re.sub(r"import 'package:flutter/material\.dart';.*?Widget build\(BuildContext context\) {", header_import, content, flags=re.DOTALL)

cards_start = content.find('// Task 1')
cards_end = content.find('],', cards_start)

dynamic_cards = '''
            if (_tasks.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'لا توجد مهام حالياً',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              ..._tasks.map((task) {
                String statusText;
                Color statusColor;
                Color statusTextColor;
                double progressValue;
                Color progressColor;

                final daysDiff = task.dueDate.difference(DateTime.now()).inDays;

                if (task.isCompleted) {
                  statusText = 'مكتمل';
                  statusColor = AppColors.success.withOpacity(0.2);
                  statusTextColor = AppColors.success;
                  progressValue = 1.0;
                  progressColor = AppColors.success;
                } else if (daysDiff < 0) {
                  statusText = 'متأخر';
                  statusColor = AppColors.warning.withOpacity(0.2);
                  statusTextColor = AppColors.warning;
                  progressValue = 0.5;
                  progressColor = AppColors.warning;
                } else if (daysDiff <= 3) {
                  statusText = 'قريب';
                  statusColor = AppColors.waiting;
                  statusTextColor = Colors.red.shade900;
                  progressValue = 0.2;
                  progressColor = AppColors.primary;
                } else {
                  statusText = 'قادم';
                  statusColor = Colors.grey.shade200;
                  statusTextColor = AppColors.textSecondary;
                  progressValue = 0.0;
                  progressColor = AppColors.upcoming;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: _buildTaskCard(
                    context: context,
                    title: task.title,
                    date: _formatDate(task.dueDate),
                    statusText: statusText,
                    statusColor: statusColor,
                    statusTextColor: statusTextColor,
                    progressValue: progressValue,
                    progressColor: progressColor,
                  ),
                );
              }),
'''

content = content[:cards_start] + dynamic_cards + content[cards_end:]

with open('lib/screens/tasks_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)
print('Done!')
