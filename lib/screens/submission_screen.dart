import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_colors.dart';
import '../repositories/submission_repository.dart';
import '../core/network/api_service.dart';
import '../core/storage/secure_storage_service.dart';

class SubmissionScreen extends StatefulWidget {
  final int taskId;
  const SubmissionScreen({super.key, required this.taskId});

  @override
  State<SubmissionScreen> createState() => _SubmissionScreenState();
}

class _SubmissionScreenState extends State<SubmissionScreen> {
  PlatformFile? _pdfFile;
  PlatformFile? _zipFile;
  bool _isUploading = false;
  String? _uploadError;
  bool _uploadSuccess = false;

  late final SubmissionRepository _submissionRepository;

  @override
  void initState() {
    super.initState();
    _submissionRepository = SubmissionRepository(ApiService());
  }

  Future<void> _pickFile(String type) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: type == 'pdf' ? ['pdf'] : ['zip'],
      withData: kIsWeb, // On Web, load bytes directly
      withReadStream: false,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        if (type == 'pdf') {
          _pdfFile = result.files.first;
        } else {
          _zipFile = result.files.first;
        }
        _uploadSuccess = false;
        _uploadError = null;
      });
    }
  }

  Future<void> _submitFiles() async {
    if (_pdfFile == null && _zipFile == null) {
      _showSnackBar('يرجى اختيار ملف واحد على الأقل', isError: true);
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadError = null;
      _uploadSuccess = false;
    });

    try {
      final userId = await SecureStorageService().getUserId() ?? 1;

      // Upload PDF
      if (_pdfFile != null) {
        await _uploadSingleFile(userId, _pdfFile!);
      }

      // Upload ZIP
      if (_zipFile != null) {
        await _uploadSingleFile(userId, _zipFile!);
      }

      if (mounted) {
        setState(() { _uploadSuccess = true; });
        _showSnackBar('تم رفع الملفات بنجاح! ✓', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _uploadError = _friendlyError(e.toString());
        });
      }
    } finally {
      if (mounted) setState(() { _isUploading = false; });
    }
  }

  Future<void> _uploadSingleFile(int userId, PlatformFile file) async {
    if (kIsWeb) {
      // Web: file.bytes is available
      final bytes = file.bytes;
      if (bytes == null) throw Exception('تعذّر قراءة بيانات الملف على Web');
      await _submissionRepository.submitFile(
        studentId: userId,
        milestoneId: widget.taskId,
        fileName: file.name,
        fileBytes: bytes,
      );
    } else {
      // Mobile / Desktop: file.path is available
      final path = file.path;
      if (path == null) throw Exception('تعذّر الوصول إلى مسار الملف');
      await _submissionRepository.submitFile(
        studentId: userId,
        milestoneId: widget.taskId,
        fileName: file.name,
        filePath: path,
      );
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('Connection') || raw.contains('SocketException')) {
      return 'تعذّر الاتصال بالخادم. تأكد من تشغيل الـ API.';
    }
    if (raw.contains('500')) return 'خطأ في الخادم (500). يرجى المحاولة لاحقاً.';
    if (raw.contains('400')) return 'بيانات الطلب غير صحيحة (400).';
    return raw.replaceAll('Exception:', '').trim();
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(
            isError ? Icons.warning_rounded : Icons.check_circle_rounded,
            color: Colors.white, size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ]),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.warning : AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Gradient Header ─────────────────────────────────────
            _buildHeader(),

            // ─── Body ────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Error banner
                    if (_uploadError != null) _errorBanner(_uploadError!),

                    // Success banner
                    if (_uploadSuccess) _successBanner(),

                    // Instructions card
                    _instructionsCard(),
                    const SizedBox(height: 24),

                    // Upload section label
                    const Text('الملفات المطلوبة',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 14),

                    // PDF Upload
                    _buildUploadCard(
                      title: 'توثيق المشروع (PDF)',
                      subtitle: 'ملف PDF يحتوي على التقرير الكامل',
                      file: _pdfFile,
                      icon: Icons.picture_as_pdf_rounded,
                      accentColor: AppColors.danger,
                      type: 'pdf',
                    ),
                    const SizedBox(height: 14),

                    // ZIP Upload
                    _buildUploadCard(
                      title: 'الكود المصدري (ZIP)',
                      subtitle: 'ملف مضغوط يحتوي على كامل الكود',
                      file: _zipFile,
                      icon: Icons.folder_zip_rounded,
                      accentColor: AppColors.warning,
                      type: 'zip',
                    ),
                    const SizedBox(height: 36),

                    // Submit Button
                    _buildSubmitButton(),

                    // Platform note for web
                    if (kIsWeb) ...[
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          '⚠ ملاحظة: رفع الملفات عبر المتصفح يتطلب تشغيل الـ API محلياً',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withValues(alpha: 0.80)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تسليم المخرجات',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            'ارفع ملفات مشروعك للحصول على التقييم',
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.80)),
          ),
        ],
      ),
    );
  }

  Widget _instructionsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'يرجى رفع ملف التوثيق (PDF) والكود المصدري (ZIP). تأكد من أن الملفات كاملة قبل الإرسال.',
              style: TextStyle(fontSize: 13, color: AppColors.primary, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard({
    required String title,
    required String subtitle,
    required PlatformFile? file,
    required IconData icon,
    required Color accentColor,
    required String type,
  }) {
    final bool hasFile = file != null;

    return GestureDetector(
      onTap: _isUploading ? null : () => _pickFile(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasFile ? AppColors.success : Colors.transparent,
            width: 2,
          ),
          boxShadow: AppColors.cardShadow,
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: hasFile ? AppColors.success.withValues(alpha: 0.12) : accentColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                hasFile ? Icons.check_circle_rounded : icon,
                color: hasFile ? AppColors.success : accentColor,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 3),
                  Text(
                    hasFile ? file.name : subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: hasFile ? AppColors.success : AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (hasFile && file.size > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      _formatFileSize(file.size),
                      style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Action icon
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: hasFile ? AppColors.success.withValues(alpha: 0.08) : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                hasFile ? Icons.edit_rounded : Icons.upload_rounded,
                color: hasFile ? AppColors.success : AppColors.textSecondary,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final bool hasFiles = _pdfFile != null || _zipFile != null;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: (_isUploading || !hasFiles) ? null : _submitFiles,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.40),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _isUploading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
                  SizedBox(width: 12),
                  Text('جارٍ الرفع...', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('إرسال للتقييم', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
      ),
    );
  }

  Widget _errorBanner(String error) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(error, style: const TextStyle(color: AppColors.danger, fontSize: 13))),
          GestureDetector(
            onTap: () => setState(() => _uploadError = null),
            child: const Icon(Icons.close_rounded, color: AppColors.danger, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _successBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text('تم رفع الملفات بنجاح وهي قيد المراجعة من المشرف.',
                style: TextStyle(color: AppColors.success, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
