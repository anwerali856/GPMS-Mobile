import codecs
import re

filepath = 'lib/screens/evaluation_screen.dart'
content = codecs.open(filepath, 'r', 'utf-8').read()

# Replace any weird score string
content = re.sub(r"score != null \? '[^']*' : '- / 100'", "score != null ? '${score} / 100' : '- / 100'", content)

codecs.open(filepath, 'w', 'utf-8').write(content)
