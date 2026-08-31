import codecs
import re

path = 'lib/screens/task_details_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

# Replace the specific block
pattern = re.compile(r"\(\_task\?\.description != null && \_task!\.description!\.isNotEmpty\) \r?\n\s*\? \_task!\.description! \r?\n\s*: '.*?'")

replacement = "((_task?.description ?? '').trim().isNotEmpty) ? _task!.description! : 'لا يوجد وصف للمرحلة'"

new_text = pattern.sub(replacement, text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(new_text)
