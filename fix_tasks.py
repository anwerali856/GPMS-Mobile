import codecs
import re

path = 'lib/screens/tasks_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

# Add SecureStorageService import if missing
if "import '../core/storage/secure_storage_service.dart';" not in text:
    text = text.replace("import '../repositories/home_repository.dart';", "import '../repositories/home_repository.dart';\nimport '../core/storage/secure_storage_service.dart';")

# Fix _loadTasks to use studentId
target_func = r"Future<void> _loadTasks\(\) async \{\s*try \{\s*final tasks = await _homeRepository\.getMilestones\(\);"
replacement_func = '''Future<void> _loadTasks() async {
    try {
      final userId = await SecureStorageService().getUserId() ?? 1;
      final tasks = await _homeRepository.getMilestones(userId);'''

text = re.sub(target_func, replacement_func, text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
