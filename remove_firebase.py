import codecs
import re

# 1. Update main.dart
filepath = 'lib/main.dart'
content = codecs.open(filepath, 'r', 'utf-8').read()

# Remove firebase imports
content = re.sub(r"import 'package:firebase_core/firebase_core.dart';\s*\n", "", content)
content = re.sub(r"import 'firebase_options.dart';\s*\n", "", content)

# Remove Firebase initialization block
firebase_init_block = r"""  try \{
    await Firebase\.initializeApp\(
      options: DefaultFirebaseOptions\.currentPlatform,
    \);
  \} catch \(e\) \{
    debugPrint\('Firebase not configured yet'\);
  \}"""
content = re.sub(firebase_init_block, "", content)

# Clean up any leftover empty lines in main()
content = re.sub(r"WidgetsFlutterBinding.ensureInitialized\(\);\s*\n\s*\n", "WidgetsFlutterBinding.ensureInitialized();\n\n", content)

codecs.open(filepath, 'w', 'utf-8').write(content)

# 2. Update pubspec.yaml
yaml_path = 'pubspec.yaml'
yaml_content = codecs.open(yaml_path, 'r', 'utf-8').read()
yaml_content = re.sub(r"\s*firebase_core:\s*\^[0-9\.]+", "", yaml_content)
yaml_content = re.sub(r"\s*firebase_auth:\s*\^[0-9\.]+", "", yaml_content)
codecs.open(yaml_path, 'w', 'utf-8').write(yaml_content)

