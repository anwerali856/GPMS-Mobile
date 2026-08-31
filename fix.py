import codecs
import re

path = 'lib/screens/profile_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

text = re.sub(r"const Text\('.*?ط£ظ†ظˆط±.*?',\s*style:\s*TextStyle\(fontSize:\s*22.*?\)\),", r"Text(_student?.name ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),", text)

text = re.sub(r"const Text\('GPMS-2026',\s*style:\s*TextStyle\(color:\s*AppColors\.textSecondary\)\),", r"Text('GPMS-\', style: const TextStyle(color: AppColors.textSecondary)),", text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
