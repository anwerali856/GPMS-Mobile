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

    # We need to find the specific Row that contains the IconButton with Icons.arrow_back
    # and change its mainAxisAlignment to start.
    
    # regex to find the Row block
    pattern = r'(Row\(\s*mainAxisAlignment:\s*MainAxisAlignment\.)center(,\s*children:\s*\[\s*IconButton\(\s*icon:\s*const\s*Icon\(Icons\.arrow_back)'
    new_content = re.sub(pattern, r'\g<1>start\g<2>', content)

    # We also have Column(crossAxisAlignment: CrossAxisAlignment.center) around the Row in some files.
    # Let's change those to start as well.
    # Pattern: child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [ Row(...arrow_back...)
    col_pattern = r'(Column\(\s*crossAxisAlignment:\s*CrossAxisAlignment\.)center(,\s*children:\s*\[\s*Row\()'
    new_content = re.sub(col_pattern, r'\g<1>start\g<2>', new_content)

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(new_content)
        
