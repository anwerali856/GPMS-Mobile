import codecs
import re

path = 'lib/screens/home_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

text = text.replace("final milestones = await _homeRepository.getMilestones();", "final milestones = await _homeRepository.getMilestones(userId);")

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
