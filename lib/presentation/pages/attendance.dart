import 'package:flutter/material.dart';
import 'package:myfschools/domain/entities/attendance.dart';
import 'package:myfschools/domain/usecases/get_student_attendance_usecase.dart';
import 'package:myfschools/domain/usecases/get_attendance_summary_usecase.dart';
import 'package:myfschools/data/repositories/attendance_repository_impl.dart';
import 'package:myfschools/data/datasources/attendance_remote_datasource.dart';
import 'package:myfschools/core/theme/app_colors.dart';

class AttendancePage extends StatefulWidget {
  final String studentId;

  const AttendancePage({super.key, required this.studentId});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  // Dependencies (In a real app, these should be injected e.g. using GetIt or Provider)
  final GetStudentAttendanceUseCase _getAttendanceUseCase =
      GetStudentAttendanceUseCase(
        AttendanceRepositoryImpl(AttendanceRemoteDataSource()),
      );
  final GetAttendanceSummaryUseCase _getSummaryUseCase =
      GetAttendanceSummaryUseCase();

  List<Attendance> _records = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await _getAttendanceUseCase.execute(widget.studentId);
      if (mounted) {
        setState(() {
          _records = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Không thể tải dữ liệu. Kiểm tra kết nối mạng!';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Điểm danh',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.success,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () {
              setState(() {
                _isLoading = true;
                _error = null;
              });
              _loadData();
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.success),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 60, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _loadData();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
              ),
            ),
          ],
        ),
      );
    }
    if (_records.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available_rounded, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Chưa có dữ liệu điểm danh.',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ],
        ),
      );
    }

    final summary = _getSummaryUseCase.execute(_records);

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.success,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---- Banner tổng kết ----
          _buildSummaryBanner(summary),
          const SizedBox(height: 16),
          // ---- Thống kê từng môn ----
          ...summary.entries.map((e) => _buildSubjectCard(e.key, e.value)),
          const SizedBox(height: 16),
          // ---- Chi tiết buổi học ----
          _buildSectionTitle('Chi tiết buổi học'),
          ..._records.map((r) => _buildRecordTile(r)),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner(Map<String, Map<String, int>> summary) {
    int total = 0, absent = 0;
    for (final s in summary.values) {
      total += s['total'] ?? 0;
      absent += s['absent'] ?? 0;
    }
    final double percent = total > 0 ? absent / total : 0;
    final bool isWarning = percent >= 0.2;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isWarning
              ? [AppColors.danger, Colors.red.shade700]
              : [AppColors.success, const Color(0xFF16A085)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            isWarning
                ? Icons.warning_amber_rounded
                : Icons.check_circle_rounded,
            color: Colors.white,
            size: 40,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isWarning ? '⚠ Cảnh báo vắng mặt!' : '✅ Điểm danh tốt',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Vắng: $absent/$total buổi (${(percent * 100).toStringAsFixed(1)}%)',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(String subjectCode, Map<String, int> stats) {
    final int total = stats['total'] ?? 0;
    final int absent = stats['absent'] ?? 0;
    final int late = stats['late'] ?? 0;
    final int present = stats['present'] ?? 0;
    final double percent = total > 0 ? absent / total : 0;
    final bool isWarning = percent >= 0.2;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subjectCode,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                _statusChip(isWarning ? 'Cảnh báo' : 'An toàn', isWarning),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _countBadge(
                  '✅ $present',
                  Colors.green.shade50,
                  Colors.green.shade700,
                ),
                const SizedBox(width: 8),
                _countBadge(
                  '❌ $absent',
                  Colors.red.shade50,
                  Colors.red.shade700,
                ),
                const SizedBox(width: 8),
                _countBadge(
                  '⏰ $late',
                  Colors.orange.shade50,
                  Colors.orange.shade700,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: Colors.grey.shade200,
                color: isWarning ? AppColors.danger : AppColors.success,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(percent * 100).toStringAsFixed(1)}% vắng mặt  ($absent/$total buổi)',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
  );

  Widget _buildRecordTile(Attendance r) {
    Color statusColor;
    IconData statusIcon;
    switch (r.status) {
      case 'Absent':
        statusColor = AppColors.danger;
        statusIcon = Icons.cancel_rounded;
        break;
      case 'Late':
        statusColor = AppColors.warning;
        statusIcon = Icons.schedule_rounded;
        break;
      case 'Excused':
        statusColor = AppColors.blue;
        statusIcon = Icons.assignment_turned_in_rounded;
        break;
      default:
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle_rounded;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.1),
          child: Icon(statusIcon, color: statusColor, size: 20),
        ),
        title: Text(
          r.subjectCode,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          r.attendDate,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),
        trailing: _statusChip(
          r.status == 'Present'
              ? 'Có mặt'
              : r.status == 'Absent'
              ? 'Vắng'
              : r.status == 'Late'
              ? 'Trễ'
              : 'Có phép',
          r.status == 'Absent',
        ),
      ),
    );
  }

  Widget _statusChip(String label, bool isWarning) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: isWarning
          ? AppColors.danger.withValues(alpha: 0.1)
          : AppColors.success.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: isWarning ? AppColors.danger : AppColors.success,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
    ),
  );

  Widget _countBadge(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
