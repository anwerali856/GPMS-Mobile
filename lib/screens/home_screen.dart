import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/student.dart';
import '../models/task_milestone.dart';
import '../core/network/api_service.dart';
import '../repositories/home_repository.dart';
import '../core/storage/secure_storage_service.dart';
import '../widgets/app_drawer.dart';
import 'main_layout.dart';
import 'task_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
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
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wifi_off_rounded, color: AppColors.danger, size: 36),
                ),
                const SizedBox(height: 20),
                const Text('تعذّر تحميل البيانات',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                const SizedBox(height: 8),
                Text(_errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() { _isLoading = true; _errorMessage = ''; });
                    _loadData();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('إعادة المحاولة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final int total = _milestones.length;
    final int completed = _milestones.where((m) => m.isCompleted).length;
    final double progress = total == 0 ? 0.0 : completed / total;
    final int progressPercent = (progress * 100).toInt();

    final List<TaskMilestone> upcomingDeadlines = (List<TaskMilestone>.from(_milestones)
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate)))
        .where((m) => !m.isCompleted)
        .take(3)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: AppDrawer(student: _student!),
      body: SafeArea(
        child: Column(
          children: [
            // ─── Hero Header ─────────────────────────────────────────
            _buildHeroHeader(),

            // ─── Scrollable Body ─────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Progress Card
                    _buildProgressCard(progressPercent, progress, completed, total),
                    const SizedBox(height: 28),

                    // Stages Section
                    _sectionHeader('المراحل الزمنية', onSeeAll: () {
                      context.findAncestorStateOfType<MainLayoutState>()?.changeTab(2);
                    }),
                    const SizedBox(height: 14),
                    if (_milestones.isEmpty)
                      _emptyState('لا توجد مراحل بعد')
                    else
                      ..._milestones.map((m) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildStageCard(m),
                          )),

                    const SizedBox(height: 24),

                    // Upcoming Deadlines
                    _sectionHeader('المواعيد القادمة'),
                    const SizedBox(height: 14),
                    if (upcomingDeadlines.isEmpty)
                      _emptyState('لا توجد مواعيد قادمة 🎉')
                    else
                      ...upcomingDeadlines.map((m) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildDeadlineCard(m),
                          )),

                    const SizedBox(height: 12),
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
  // Hero Header
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildHeroHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Menu button
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Scaffold.of(ctx).openDrawer(),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.menu_rounded, color: Colors.white, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Greeting text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً بك، ${_student?.name.split(' ').first ?? 'طالب'} 👋',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _student?.projectTitle ?? 'نظام إدارة مشاريع التخرج',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.80),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Avatar circle
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.40), width: 2),
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Progress Card (Gradient + motivational text)
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildProgressCard(int percent, double progress, int completed, int total) {
    String motivation;
    if (percent == 100) {
      motivation = 'أحسنت! اكتملت جميع المراحل 🎉';
    } else if (percent >= 75) {
      motivation = 'رائع! أنت على وشك الانتهاء 💪';
    } else if (percent >= 50) {
      motivation = 'في المنتصف، واصل التقدم 🚀';
    } else if (percent > 0) {
      motivation = 'بداية جيدة، لا تتوقف 📚';
    } else {
      motivation = 'ابدأ مشروعك وأحرز تقدمك! ✨';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.30),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إنجاز المشروع',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '$percent%',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  motivation,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Right: stats column
          Column(
            children: [
              _statBubble('$completed', 'مكتملة'),
              const SizedBox(height: 10),
              _statBubble('${total - completed}', 'متبقية'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBubble(String value, String label) {
    return Container(
      width: 70,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.white70)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Section Header
  // ─────────────────────────────────────────────────────────────────────
  Widget _sectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              backgroundColor: AppColors.primary.withValues(alpha: 0.06),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('عرض الكل', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Stage Card
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildStageCard(TaskMilestone m) {
    final isCompleted = m.isCompleted;
    final daysLeft = m.dueDate.difference(DateTime.now()).inDays;
    
    final isLate = !isCompleted && daysLeft < 0;
    final isUrgent = !isCompleted && daysLeft >= 0 && daysLeft <= 3;

    final Color iconBg = isCompleted
        ? AppColors.success.withValues(alpha: 0.12)
        : (isLate || isUrgent)
            ? AppColors.danger.withValues(alpha: 0.12)
            : AppColors.primary.withValues(alpha: 0.08);
            
    final Color iconColor = isCompleted
        ? AppColors.success
        : (isLate || isUrgent)
            ? AppColors.danger
            : AppColors.primary;
            
    final IconData icon = isCompleted
        ? Icons.check_circle_rounded
        : (isLate || isUrgent)
            ? Icons.warning_amber_rounded
            : Icons.pending_rounded;

    String timeText;
    if (isCompleted) {
      timeText = 'مكتملة ✓';
    } else if (isLate) {
      timeText = 'متأخرة ⚠';
    } else {
      timeText = 'يتبقى $daysLeft يوم';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TaskDetailsScreen(taskId: m.id)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.cardShadow,
          border: (isLate || isUrgent) ? Border.all(color: AppColors.danger.withValues(alpha: 0.25)) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
                  const SizedBox(height: 4),
                  Text(
                    timeText,
                    style: TextStyle(
                      fontSize: 12, 
                      color: isCompleted ? AppColors.success : (isLate || isUrgent) ? AppColors.danger : AppColors.textSecondary
                    ),
                  ),
                ],
              ),
            ),
            if (isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('مكتمل', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.bold)),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('عرض', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                    SizedBox(width: 4),
                    Icon(Icons.visibility_outlined, color: AppColors.primary, size: 14),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────
  // Deadline Card
  // ─────────────────────────────────────────────────────────────────────
  Widget _buildDeadlineCard(TaskMilestone m) {
    final daysLeft = m.dueDate.difference(DateTime.now()).inDays;
    final isLate = daysLeft < 0;
    final isUrgent = daysLeft >= 0 && daysLeft <= 3;
    const monthNames = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];

    final bool showDanger = isLate || isUrgent;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TaskDetailsScreen(taskId: m.id)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.cardShadow,
          border: showDanger ? Border.all(color: AppColors.danger.withValues(alpha: 0.25)) : null,
        ),
        child: Row(
          children: [
            // Date bubble
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: showDanger ? AppColors.danger.withValues(alpha: 0.10) : AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    monthNames[m.dueDate.month - 1],
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: showDanger ? AppColors.danger : AppColors.primary),
                  ),
                  Text(
                    m.dueDate.day.toString().padLeft(2, '0'),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: showDanger ? AppColors.danger : AppColors.primary, height: 1.2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
                  const SizedBox(height: 4),
                  Text(
                    daysLeft > 0 ? 'تبقى $daysLeft يوم' : daysLeft == 0 ? '⚠ اليوم هو الموعد النهائي' : '🔴 متأخرة',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: showDanger ? AppColors.danger : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left_rounded, color: showDanger ? AppColors.danger : AppColors.textLight),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Center(
        child: Text(msg, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
      ),
    );
  }
}
