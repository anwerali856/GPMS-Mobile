import codecs

path = 'lib/screens/profile_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

# Fix the broken lines
text = text.replace(\"const Text('ط£ظ†ظˆط± ط¹ظ„ظٹ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),\", \"Text(_student?.name ?? 'ط§ظ„ط·ط§ظ„ط¨', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),\")
text = text.replace(\"Text('GPMS-\', style: const TextStyle(color: AppColors.textSecondary)),\", \"Text('GPMS-\', style: const TextStyle(color: AppColors.textSecondary)),\")

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
