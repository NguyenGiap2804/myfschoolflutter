import 'package:myfschools/domain/entities/attendance.dart';
import 'package:myfschools/domain/repositories/attendance_repository.dart';

class GetStudentAttendanceUseCase {
  final IAttendanceRepository repository;

  GetStudentAttendanceUseCase(this.repository);

  Future<List<Attendance>> execute(String studentId) async {
    return await repository.getStudentAttendance(studentId);
  }
}
