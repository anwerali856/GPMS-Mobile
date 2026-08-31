import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../core/network/api_service.dart';
import '../repositories/submission_repository.dart';
import '../core/storage/secure_storage_service.dart';
import '../models/task_submission.dart';

class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({super.key});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  late final SubmissionRepository _submissionRepository;
  bool _isLoading = true;
  String _errorMessage = '';
  TaskSubmission? _latestSubmission;

  @override
  void initState() {
    super.initState();
    _submissionRepository = SubmissionRepository(ApiService());
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final userId = await SecureStorageService().getUserId() ?? 1;
      final submissions = await _submissionRepository.getSubmissions(userId);
      setState(() {
        if (submissions.isNotEmpty) {
          _latestSubmission = submissions.last;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.10), shape: BoxShape.circle),
                  child: const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 36),
                ),
                const SizedBox(height: 20),
                const Text('تعذّر تحميل بيانات التقييم',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () { setState(() { _isLoading = true; _errorMessage = ''; }); _loadData(); },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('إعادة المحاولة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final hasFeedback = _latestSubmission?.feedback != null && _latestSubmission!.feedback!.isNotEmpty;
    final status = _latestSubmission?.status ?? 'Pending';
    final score = _latestSubmission?.score;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ─── Gradient Header ─────────────────────────────────────
            _buildHeader(score, status),

            // ─── Cards ───────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                child: Column(
                  children: [
                    // Supervisor Notes
                    _buildNotesCard(hasFeedback),
                    const SizedBox(height: 20),

                    // Details
                    _buildDetailsCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Gradient Header with Score
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildHeader(dynamic score, String status) {
    final bool hasScore = score != null;
    final int scoreVal = hasScore ? (score is int ? score : int.tryParse(score.toString()) ?? 0) : 0;
    final double scoreFraction = hasScore ? (scoreVal / 100).clamp(0.0, 1.0) : 0.0;

    // Determine status color
    Color statusBg, statusFg;
    String displayStatus = status;
    if (status.toLowerCase().contains('accept') || status == 'مقبول' || status.toLowerCase() == 'completed') {
      statusBg = AppColors.success.withValues(alpha: 0.20);
      statusFg = AppColors.success;
      if (status.toLowerCase() == 'completed') displayStatus = 'مكتمل';
    } else if (status.toLowerCase().contains('reject')) {
      statusBg = AppColors.danger.withValues(alpha: 0.20);
      statusFg = AppColors.danger;
      if (status.toLowerCase() == 'rejected') displayStatus = 'مرفوض';
    } else {
      statusBg = Colors.white.withValues(alpha: 0.20);
      statusFg = Colors.white;
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.scoreGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('تقييم المشروع',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20)),
                child: Text(displayStatus,
                    style: TextStyle(color: statusFg, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Score display
          Center(
            child: Column(
              children: [
                Text(
                  hasScore ? '$scoreVal' : '--',
                  style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.white, height: 1.0),
                ),
                const SizedBox(height: 12),
                Text(hasScore ? 'الدرجة الممنوحة: $scoreVal / 100' : 'الدرجة الممنوحة: -- / 100',
                    style: const TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Score progress bar
          if (hasScore) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: scoreFraction,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0', style: TextStyle(color: Colors.white60, fontSize: 11)),
                Text('100', style: TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Cards
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildNotesCard(bool hasFeedback) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.comment_rounded, color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('ملاحظات المشرف',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: const Border(right: BorderSide(color: AppColors.primary, width: 4)),
              ),
              child: Text(
                hasFeedback ? _latestSubmission!.feedback! : 'لا توجد ملاحظات من المشرف بعد.',
                style: const TextStyle(color: AppColors.textDark, height: 1.65, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_rounded, color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('تفاصيل التقييم',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          _detailRow('عنوان المهمة', _latestSubmission?.title ?? '---'),
          const Divider(height: 1, color: Color(0xFFF0F0F0), indent: 18, endIndent: 18),
          _detailRow('تاريخ التقديم',
              _latestSubmission?.submissionDate.toString().split(' ')[0] ?? '---',
              isLast: true),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}
