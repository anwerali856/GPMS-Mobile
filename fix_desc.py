import codecs
import re

path = 'lib/screens/task_details_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

target_pattern = re.compile(r"Text\(\s*'لا يوجد وصف للمرحلة',\s*style:\s*const\s*TextStyle\(color:\s*AppColors\.textSecondary,\s*height:\s*1\.6\),\s*\),")

replacement = """Text(
                      (_task?.description != null && _task!.description!.isNotEmpty) 
                          ? _task!.description! 
                          : 'لا يوجد وصف للمرحلة',
                      style: const TextStyle(color: AppColors.textSecondary, height: 1.6),
                    ),"""

text = target_pattern.sub(replacement, text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
