import codecs
import re

# 1. Update android/app/build.gradle.kts
filepath = 'android/app/build.gradle.kts'
content = codecs.open(filepath, 'r', 'utf-8').read()

# Remove google-services plugin
content = re.sub(r"id\(\"com\.google\.gms\.google-services\"\)", "", content)

codecs.open(filepath, 'w', 'utf-8').write(content)
