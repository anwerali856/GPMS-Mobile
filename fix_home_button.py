import codecs
import re

path = 'lib/screens/home_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

# Add import
if "import 'main_layout.dart';" not in text:
    text = text.replace("import '../widgets/app_drawer.dart';", "import '../widgets/app_drawer.dart';\nimport 'main_layout.dart';")

pattern = re.compile(r'TextButton\(\s*onPressed:\s*\(\)\s*\{\},\s*child:\s*const\s*Text\(')

new_btn = '''TextButton(
                  onPressed: () {
                    final mainLayoutState = context.findAncestorStateOfType<MainLayoutState>();
                    mainLayoutState?.changeTab(2);
                  },
                  child: const Text('''

text = pattern.sub(new_btn, text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
