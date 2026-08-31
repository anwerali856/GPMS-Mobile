import codecs
path = 'lib/screens/task_details_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    lines = f.readlines()

for i, line in enumerate(lines):
    if 'style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),' in line:
        lines[i-1] = "                          'تاريخ الاستحقاق: \',\n"
        break

with codecs.open(path, 'w', 'utf-8') as f:
    f.writelines(lines)
