import os
import re

files_to_fix = [
    'lib/screens/evaluation_screen.dart',
    'lib/screens/submission_screen.dart',
    'lib/screens/profile_screen.dart',
    'lib/screens/task_details_screen.dart'
]

for filepath in files_to_fix:
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Change all MainAxisAlignment.center in the header blocks to start
    # Let's just blindly change MainAxisAlignment.center to MainAxisAlignment.start
    # ONLY inside the Fixed Header section.
    
    parts = content.split('// Fixed Header')
    if len(parts) > 1:
        header_part = parts[1].split('// Scrollable Content')[0]
        new_header = header_part.replace('MainAxisAlignment.center', 'MainAxisAlignment.start')
        content = parts[0] + '// Fixed Header' + new_header + '// Scrollable Content' + parts[1].split('// Scrollable Content')[1]
        
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
