import codecs
filepath = 'lib/screens/submission_screen.dart'
content = codecs.open(filepath, 'r', 'utf-8').read()

content = content.replace('const SubmissionScreen({super.key, required this.taskId});', 'const SubmissionScreen({super.key, this.taskId = 13});')
content = content.replace('import \'dart:io\';', '')

codecs.open(filepath, 'w', 'utf-8').write(content)

filepath_td = 'lib/screens/task_details_screen.dart'
content_td = codecs.open(filepath_td, 'r', 'utf-8').read()
content_td = content_td.replace('import \'dart:io\';', '')
codecs.open(filepath_td, 'w', 'utf-8').write(content_td)
