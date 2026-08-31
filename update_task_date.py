import re

with open('lib/screens/task_details_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace due date
content = re.sub(
    r"const Expanded\(\s*child: Text\(\s*'تاريخ استحقاق: 21 أكتوبر 2023',\s*style: TextStyle\(color: AppColors.textSecondary, fontSize: 12\),\s*overflow: TextOverflow.ellipsis,\s*\),\s*\),",
    r"Expanded(\n                        child: Text(\n                          'تاريخ الاستحقاق: ${_formatDate(_task?.dueDate)}',\n                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),\n                          overflow: TextOverflow.ellipsis,\n                        ),\n                      ),",
    content
)

# Replace days left
content = re.sub(
    r"const Text\(\s*'متبقي 4 أيام',\s*style: TextStyle\(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12\),\s*\),",
    r"Text(\n                        daysDiff < 0\n                            ? 'متأخر ${daysDiff.abs()} أيام'\n                            : 'متبقي $daysDiff أيام',\n                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12),\n                      ),",
    content
)

with open('lib/screens/task_details_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)
print('Done!')
