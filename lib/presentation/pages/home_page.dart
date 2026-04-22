import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/student_portal_controller.dart';
import 'package:myfschools/presentation/pages/attendance.dart';
import 'package:myfschools/presentation/pages/exam_schedule.dart';
import 'package:myfschools/presentation/pages/notification_page.dart';
import 'package:myfschools/presentation/pages/sendreport.dart';
import 'package:myfschools/presentation/pages/student_grade_screen.dart';
import 'package:myfschools/presentation/pages/weeklytimeable.dart';

class HomePage extends StatefulWidget {
  final String studentId;
  final String fullName;
  final String email;

  const HomePage({
    super.key,
    required this.studentId,
    required this.fullName,
    required this.email,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final StudentPortalController _studentPortalController =
      StudentPortalController();

  StudentDashboardData? _dashboard;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _studentPortalController.fetchDashboard();
    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      setState(() {
        _dashboard = null;
        _error = result.error.message;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _dashboard = result.data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        color: AppColors.blue,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _buildBanner(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Chức năng chính',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.95,
                ),
                delegate: SliverChildListDelegate([
                  _featureCard(
                    Icons.description_rounded,
                    'Gửi đơn',
                    AppColors.danger,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const Sendreport()),
                    ),
                  ),
                  _featureCard(
                    Icons.calendar_month_rounded,
                    'Lịch học',
                    AppColors.blue,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            Weeklytimetable(studentId: widget.studentId),
                      ),
                    ),
                  ),
                  _featureCard(
                    Icons.campaign_rounded,
                    'Thông báo',
                    AppColors.warning,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationPage(),
                      ),
                    ),
                  ),
                  _featureCard(
                    Icons.bar_chart_rounded,
                    'Điểm số',
                    AppColors.success,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            StudentGradeScreen(studentId: widget.studentId),
                      ),
                    ),
                  ),
                  _featureCard(
                    Icons.event_note_rounded,
                    'Lịch thi',
                    AppColors.purple,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ExamSchedule()),
                    ),
                  ),
                  _featureCard(
                    Icons.how_to_reg_rounded,
                    'Điểm danh',
                    const Color(0xFF1ABC9C),
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AttendancePage(studentId: widget.studentId),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: _buildScheduleSection(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: _buildExamSection(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final displayedStudentId = (_dashboard?.studentCode ?? widget.studentId)
        .trim();
    final unreadCount = _dashboard?.unreadNotifications ?? 0;

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 16,
        left: 24,
        right: 24,
        bottom: 28,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: AppColors.adminGradient),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_rounded,
                    size: 24,
                    color: AppColors.blue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xin chào,',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    widget.fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationPage()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: unreadCount > 0
                      ? Badge(
                          label: Text('$unreadCount'),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        )
                      : const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'MSSV: $displayedStudentId  |  ${widget.email}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    if (_isLoading) {
      return _infoCard(
        child: const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Đang tải dashboard học sinh...')),
          ],
        ),
      );
    }

    if (_error != null) {
      return _infoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Không thể tải dữ liệu tổng quan.',
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _loadDashboard,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    final dashboard = _dashboard;
    if (dashboard == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        _infoCard(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  color: AppColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  dashboard.unreadNotifications > 0
                      ? 'Bạn có ${dashboard.unreadNotifications} thông báo chưa đọc và ${dashboard.pendingRequests} đơn đang theo dõi.'
                      : 'Hôm nay có ${dashboard.todaySchedules.length} buổi học và ${dashboard.upcomingExams.length} kỳ thi sắp tới.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF2980B9),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _summaryCard(
              'GPA hiện tại',
              dashboard.currentGpa.toStringAsFixed(2),
              Icons.school_rounded,
              AppColors.blue,
            ),
            _summaryCard(
              'Buổi vắng',
              '${dashboard.absentCount}',
              Icons.event_busy_rounded,
              AppColors.danger,
            ),
            _summaryCard(
              'Thông báo mới',
              '${dashboard.unreadNotifications}',
              Icons.notifications_active_rounded,
              AppColors.warning,
            ),
            _summaryCard(
              'Đơn chờ xử lý',
              '${dashboard.pendingRequests}',
              Icons.pending_actions_rounded,
              AppColors.success,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScheduleSection() {
    final schedules =
        _dashboard?.todaySchedules ?? const <StudentSchedulePreview>[];

    return _sectionCard(
      title: 'Lịch học hôm nay',
      actionText: 'Xem tất cả',
      onAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Weeklytimetable(studentId: widget.studentId),
          ),
        );
      },
      child: schedules.isEmpty
          ? _emptyState('Hôm nay chưa có buổi học nào.')
          : Column(
              children: schedules
                  .map(
                    (item) => _lineCard(
                      icon: Icons.menu_book_rounded,
                      color: AppColors.blue,
                      title: '${item.subjectCode} • ${item.subjectName}',
                      subtitle:
                          'Slot ${item.slotNo} • ${item.timeRange} • Phòng ${item.room}',
                      trailing: item.classCode,
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _buildExamSection() {
    final exams = _dashboard?.upcomingExams ?? const <StudentExamPreview>[];

    return _sectionCard(
      title: 'Kỳ thi sắp tới',
      actionText: 'Xem lịch thi',
      onAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExamSchedule()),
        );
      },
      child: exams.isEmpty
          ? _emptyState('Chưa có lịch thi sắp tới.')
          : Column(
              children: exams
                  .map(
                    (item) => _lineCard(
                      icon: Icons.event_note_rounded,
                      color: AppColors.purple,
                      title: '${item.subjectCode} • ${item.subjectName}',
                      subtitle:
                          '${item.examType} • ${item.examDate} • ${item.timeRange}',
                      trailing: item.room,
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _infoCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.blue.withValues(alpha: 0.08),
            AppColors.blue.withValues(alpha: 0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.2)),
      ),
      child: child,
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(icon, color: color, size: 18),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (actionText != null && onAction != null)
                TextButton(onPressed: onAction, child: Text(actionText)),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _lineCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ),
    );
  }

  Widget _featureCard(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
