import codecs

def replace_in_file(filepath, old_str, new_str):
    content = codecs.open(filepath, 'r', 'utf-8').read()
    content = content.replace(old_str, new_str)
    codecs.open(filepath, 'w', 'utf-8').write(content)

replace_in_file('lib/screens/submission_screen.dart', 'import \'../core/constants/app_colors.dart\';', 'import \'../theme/app_colors.dart\';')
replace_in_file('lib/screens/submission_screen.dart', 'import \'../services/secure_storage_service.dart\';', 'import \'../core/storage/secure_storage_service.dart\';')
replace_in_file('lib/screens/task_details_screen.dart', 'import \'../core/constants/app_colors.dart\';', 'import \'../theme/app_colors.dart\';')
