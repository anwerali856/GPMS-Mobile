import re

with open('lib/screens/tasks_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace(
    'Widget _buildTaskCard({\n    required BuildContext context,\n    required String title,',
    'Widget _buildTaskCard({\n    required BuildContext context,\n    required int taskId,\n    required String title,'
)

content = content.replace(
    'Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskDetailsScreen()));',
    'Navigator.push(context, MaterialPageRoute(builder: (_) => TaskDetailsScreen(taskId: taskId)));'
)

content = content.replace(
    '_buildTaskCard(\n                    context: context,\n                    title: task.title,',
    '_buildTaskCard(\n                    context: context,\n                    taskId: task.id,\n                    title: task.title,'
)

with open('lib/screens/tasks_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)
print('Done!')
