import codecs

path = 'lib/screens/submission_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

text = text.replace('FilePicker.platform.pickFiles', 'FilePicker.pickFiles')

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
