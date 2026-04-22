import 'package:myfschools/domain/entities/attendance.dart';

class GetAttendanceSummaryUseCase {
  Map<String, Map<String, int>> execute(List<Attendance> records) {
    final Map<String, Map<String, int>> result = {};
    for (final r in records) {
      result.putIfAbsent(
        r.subjectCode,
        () => {'total': 0, 'present': 0, 'absent': 0, 'late': 0},
      );
      result[r.subjectCode]!['total'] =
          (result[r.subjectCode]!['total'] ?? 0) + 1;
      switch (r.status) {
        case 'Present':
          result[r.subjectCode]!['present'] =
              (result[r.subjectCode]!['present'] ?? 0) + 1;
          break;
        case 'Absent':
          result[r.subjectCode]!['absent'] =
              (result[r.subjectCode]!['absent'] ?? 0) + 1;
          break;
        case 'Late':
          result[r.subjectCode]!['late'] =
              (result[r.subjectCode]!['late'] ?? 0) + 1;
          break;
        case 'Excused':
          result[r.subjectCode]!['present'] =
              (result[r.subjectCode]!['present'] ?? 0) + 1;
          break;
      }
    }
    return result;
  }
}
