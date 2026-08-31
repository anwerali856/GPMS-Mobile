import codecs
path = 'lib/screens/task_details_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

text = text.replace("'تاريخ الاستحقاق: ',", "'تاريخ الاستحقاق: \',")
with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
