import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'login_screen.dart';
import '../core/network/api_service.dart';
import '../repositories/home_repository.dart';
import '../core/storage/secure_storage_service.dart';
import '../models/student.dart';
import '../models/task_milestone.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final HomeRepository _homeRepository;
  bool _isLoading = true;
  String _errorMessage = '';
  Student? _student;
  List<TaskMilestone> _milestones = [];

  @override
  void initState() {
    super.initState();
    _homeRepository = HomeRepository(ApiService());
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final userId = await SecureStorageService().getUserId() ?? 1;
      final student = await _homeRepository.getStudentProfile(userId);
      final milestones = await _homeRepository.getMilestones(userId);
      setState(() {
        _student = student;
        _milestones = milestones;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }


  String get _initials {
    final parts = (_student?.name ?? 'ط').trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0];
    return 'ط';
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('حدث خطأ أثناء تحميل البيانات', style: TextStyle(color: AppColors.danger)),
              const SizedBox(height: 8),
              Text(_errorMessage, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () { setState(() { _isLoading = true; _errorMessage = ''; }); _loadData(); },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ─── Gradient Hero Section ──────────────────────────────
              _buildHero(),

              // ─── Content ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  children: [
                    // Project Card
                    _buildProjectCard(),
                    const SizedBox(height: 20),

                    // Personal Info
                    _buildInfoSection(
                      icon: Icons.person_rounded,
                      title: 'المعلومات الشخصية',
                      rows: [
                        _InfoRow('الاسم الكامل', _student?.name ?? ''),
                        _InfoRow('البريد الإلكتروني', _student?.email ?? '', isLast: true),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Account status
                    _buildInfoSection(
                      icon: Icons.shield_rounded,
                      title: 'بيانات الحساب',
                      rows: [
                        const _InfoRow('حالة الحساب', 'نشط ✓', valueColor: AppColors.success, isLast: true),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Logout
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        ),
                        icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
                        label: const Text('تسجيل الخروج',
                            style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold, fontSize: 15)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.danger.withValues(alpha: 0.40)),
                          backgroundColor: AppColors.danger.withValues(alpha: 0.04),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Hero
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'الملف الشخصي',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          const SizedBox(height: 24),
          // Avatar
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.50), width: 3),
            ),
            child: Center(
              child: Text(_initials,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 14),
          Text(_student?.name ?? 'الطالب',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          // Badge chips
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              _heroBadge(Icons.verified_user_rounded, 'طالب نشط'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Project Card
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildProjectCard() {
    // Real progress from API milestones
    final int total = _milestones.length;
    final int done = _milestones.where((m) => m.isCompleted).length;
    final double progress = total == 0 ? 0.0 : done / total;
    final int progressPercent = (progress * 100).toInt();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withValues(alpha: 0.06), AppColors.primary.withValues(alpha: 0.02)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.folder_special_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              const Text('المشروع الحالي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _student?.projectTitle ?? 'لا يوجد مشروع مسجل',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('التقدم الإجمالي', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Text('$progressPercent%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.primary.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Info Section
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildInfoSection({required IconData icon, required String title, required List<_InfoRow> rows}) {
    return Container(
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
                  child: Icon(icon, color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          ...rows.map((row) => _buildInfoRow(row)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(_InfoRow row) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(row.label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  row.value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: row.valueColor ?? AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!row.isLast) const Divider(height: 1, color: Color(0xFFF0F0F0), indent: 18, endIndent: 18),
      ],
    );
  }
}

class _InfoRow {
  final String label;
  final String value;
  final bool isLast;
  final Color? valueColor;
  const _InfoRow(this.label, this.value, {this.isLast = false, this.valueColor});
}
