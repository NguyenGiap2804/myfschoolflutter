import 'package:myfschools/domain/entities/attendance.dart';
import 'package:myfschools/domain/repositories/attendance_repository.dart';

class GetAttendanceClassesUseCase {
  final IAttendanceRepository repository;
  GetAttendanceClassesUseCase(this.repository);

  Future<List<AttendanceClassInfo>> execute() async {
    return await repository.getClasses();
  }
}

class GetStudentsInClassUseCase {
  final IAttendanceRepository repository;
  GetStudentsInClassUseCase(this.repository);

  Future<List<StudentInClass>> execute(String classCode) async {
    return await repository.getStudentsByClass(classCode);
  }
}

class GetClassSessionUseCase {
  final IAttendanceRepository repository;
  GetClassSessionUseCase(this.repository);

  Future<List<Attendance>> execute(String classCode, String date) async {
    return await repository.getSession(classCode, date);
  }
}

class SaveAttendanceBatchUseCase {
  final IAttendanceRepository repository;
  SaveAttendanceBatchUseCase(this.repository);

  Future<bool> execute(List<Attendance> records) async {
    return await repository.saveBatch(records);
  }
}
