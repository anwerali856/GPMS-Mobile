import codecs
import re

path = 'lib/screens/task_details_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

target = r"\(\_task\?\.description != null && \_task!\.description!\.isNotEmpty\) \n                          \? \_task!\.description! \n                          : 'ظ„ط§ ظٹظˆط¬ط¯ ظˆطµظپ ظ„ظ„ظ…ط±ط­ظ„ط©'"

replacement = r"((_task?.description ?? '').trim().isNotEmpty) ? _task!.description! : 'لا يوجد وصف للمرحلة'"

# We will just do a simple replacement
text = text.replace("(_task?.description != null && _task!.description!.isNotEmpty) \n                          ? _task!.description! \n                          : 'ظ„ط§ ظٹظˆط¬ط¯ ظˆطµظپ ظ„ظ„ظ…ط±ط­ظ„ط©'", "((_task?.description ?? '').trim().isNotEmpty) ? _task!.description! : 'لا يوجد وصف للمرحلة'")

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
