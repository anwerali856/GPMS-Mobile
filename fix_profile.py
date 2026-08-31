import codecs
import re

path = 'lib/screens/profile_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

# Add import if not present
if 'secure_storage_service.dart' not in text:
    text = text.replace("import '../repositories/home_repository.dart';", "import '../repositories/home_repository.dart';\nimport '../core/storage/secure_storage_service.dart';")

# Change getStudentProfile(1) to getUserId
old_fetch = r"final student = await _homeRepository\.getStudentProfile\(1\);"
new_fetch = '''final userId = await SecureStorageService().getUserId() ?? 1;
      final student = await _homeRepository.getStudentProfile(userId);'''

text = re.sub(old_fetch, new_fetch, text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
