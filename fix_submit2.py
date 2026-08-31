import codecs
import re

path = 'lib/screens/submission_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

pattern = re.compile(r'setState\(\(\) => _isSubmitting = true\);\s*try \{.*?\bNavigator\.pushReplacement\(context, MaterialPageRoute\(builder: \(_\) => const EvaluationScreen\(\)\)\);\s*\} catch \(e\) \{', re.DOTALL)

new_submit = '''setState(() => _isSubmitting = true);
    try {
      if (_pdfFile != null && _pdfFile!.path != null) {
        await _submissionRepository.submitFile(
          studentId: 1,
          milestoneId: 13,
          filePath: _pdfFile!.path!,
          fileName: _pdfFile!.name,
        );
      }
      if (_zipFile != null && _zipFile!.path != null) {
        await _submissionRepository.submitFile(
          studentId: 1,
          milestoneId: 13,
          filePath: _zipFile!.path!,
          fileName: _zipFile!.name,
        );
      }
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('طھظ… ط±ظپط¹ ط§ظ„ظ…ظ„ظپط§طھ ط¨ظ†ط¬ط§ط­'), backgroundColor: AppColors.success),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const EvaluationScreen()));
    } catch (e) {'''

text = pattern.sub(new_submit, text)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
