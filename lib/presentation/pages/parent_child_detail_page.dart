import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/parent_portal_controller.dart';
import 'package:myfschools/presentation/pages/parent_request_form_page.dart';

class ParentChildDetailPage extends StatefulWidget {
  final ParentChildItem child;

  const ParentChildDetailPage({super.key, required this.child});

  @override
  State<ParentChildDetailPage> createState() => _ParentChildDetailPageState();
}

class _ParentChildDetailPageState extends State<ParentChildDetailPage> {
  final ParentPortalController _controller = ParentPortalController();

  ParentChildOverview? _overview;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  Future<void> _loadOverview() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _controller.fetchChildOverview(widget.child.studentId);
    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      setState(() {
        _overview = null;
        _error = result.error.message;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _overview = result.data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = _overview?.child ?? widget.child;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          child.fullName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: child.attendanceWarning
            ? AppColors.warning
            : AppColors.success,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ParentRequestFormPage(initialChild: child),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadOverview,
        child: _buildBody(child),
      ),
    );
  }

  Widget _buildBody(ParentChildItem child) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.success),
      );
    }

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          const Icon(Icons.cloud_off_rounded, size: 56, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      );
    }

    final overview = _overview;
    if (overview == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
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
              Text(
                '${child.studentCode} • ${child.relationshipLabel}',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _metricChip(
                    'GPA',
                    overview.gradeSummary.averageGpa.toStringAsFixed(2),
                    AppColors.blue,
                  ),
                  _metricChip(
                    'Điểm TB',
                    overview.gradeSummary.averageScore.toStringAsFixed(1),
                    AppColors.success,
                  ),
                  _metricChip(
                    'Buổi vắng',
                    '${overview.attendanceSummary.absentCount}',
                    AppColors.danger,
                  ),
                  _metricChip(
                    'Tình trạng',
                    child.attendanceWarning ? 'Cần chú ý' : 'Ổn định',
                    child.attendanceWarning
                        ? AppColors.warning
                        : AppColors.success,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _sectionCard(
          title: 'Lịch học hôm nay',
          child: overview.todaySchedules.isEmpty
              ? _emptyState('Hôm nay không có buổi học nào.')
              : Column(
                  children: overview.todaySchedules.map((item) {
                    return _lineCard(
                      icon: Icons.menu_book_rounded,
                      color: AppColors.blue,
                      title: '${item.subjectCode} • ${item.subjectName}',
                      subtitle:
                          'Slot ${item.slotNo} • ${item.timeRange} • Phòng ${item.room}',
                    );
                  }).toList(),
                ),
        ),
        const SizedBox(height: 16),
        _sectionCard(
          title: 'Kỳ thi sắp tới',
          child: overview.upcomingExams.isEmpty
              ? _emptyState('Chưa có lịch thi sắp tới.')
              : Column(
                  children: overview.upcomingExams.map((item) {
                    return _lineCard(
                      icon: Icons.event_note_rounded,
                      color: AppColors.purple,
                      title: '${item.subjectCode} • ${item.subjectName}',
                      subtitle:
                          '${item.examType} • ${item.examDate} • ${item.timeRange}',
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _metricChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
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
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ),
    );
  }
}
