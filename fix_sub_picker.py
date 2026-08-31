import codecs
filepath = 'lib/screens/submission_screen.dart'
content = codecs.open(filepath, 'r', 'utf-8').read()
content = content.replace('FilePicker.platform.pickFiles(', 'FilePicker.platform?.pickFiles(')
# wait no, let's just use FilePicker.pickFiles(
content = content.replace('FilePicker.platform?.pickFiles(', 'FilePicker.pickFiles(')
content = content.replace('FilePicker.platform.pickFiles(', 'FilePicker.pickFiles(')
codecs.open(filepath, 'w', 'utf-8').write(content)
