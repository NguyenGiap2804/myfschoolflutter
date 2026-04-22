import 'package:myfschools/domain/entities/attendance.dart';

abstract class IAttendanceRepository {
  Future<List<Attendance>> getStudentAttendance(String studentId);
  Future<List<Attendance>> getAllAttendance();
  Future<List<AttendanceClassInfo>> getClasses();
  Future<List<StudentInClass>> getStudentsByClass(String classCode);
  Future<List<Attendance>> getSession(String classCode, String date);
  Future<bool> saveBatch(List<Attendance> records);
  Future<bool> addAttendance(Attendance attendance);
  Future<bool> updateAttendance(Attendance attendance);
  Future<bool> deleteAttendance(int id);
}
