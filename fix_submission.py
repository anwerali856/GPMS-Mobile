import codecs
import re

path = 'lib/screens/submission_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

if 'secure_storage_service.dart' not in text:
    text = text.replace("import '../repositories/submission_repository.dart';", "import '../repositories/submission_repository.dart';\nimport '../core/storage/secure_storage_service.dart';")

pattern = re.compile(r'setState\(\(\) => _isSubmitting = true\);\s*try \{', re.DOTALL)

new_submit = '''setState(() => _isSubmitting = true);
    try {
      final userId = await SecureStorageService().getUserId() ?? 1;'''

text = pattern.sub(new_submit, text)

# Replace studentId: 1 with studentId: userId
text = text.replace('studentId: 1,', 'studentId: userId,')

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
