import codecs

path = 'lib/screens/submission_screen.dart'
with codecs.open(path, 'r', 'utf-8') as f:
    text = f.read()

old_submit = '''    setState(() => _isSubmitting = true);
    try {
      final submission = TaskSubmission(
        id: 0,
        title: 'طھط³ظ„ظٹظ… ط§ظ„ظ…ط´ط±ظˆط¹',
        description: 'طھظ… ط±ظپط¹ ط§ظ„ظ…ط´ط±ظˆط¹ ط¨ظ†ط¬ط§ط­',
        imagePath: _pdfFile?.name ?? _zipFile?.name ?? 'file.pdf',
        studentId: 1,
        milestoneId: 13,
        submissionDate: DateTime.now(),
        status: 'Pending',
      );
      await _submissionRepository.submitTask(submission);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('طھظ… ط±ظپط¹ ط§ظ„ظ…ظ„ظپ ط¨ظ†ط¬ط§ط­'), backgroundColor: AppColors.success),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const EvaluationScreen()));
    } catch (e) {'''

new_submit = '''    setState(() => _isSubmitting = true);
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

text = text.replace(old_submit, new_submit)

with codecs.open(path, 'w', 'utf-8') as f:
    f.write(text)
