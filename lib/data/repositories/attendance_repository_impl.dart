import 'package:myfschools/data/datasources/attendance_remote_datasource.dart';
import 'package:myfschools/data/models/attendance_model.dart';
import 'package:myfschools/domain/entities/attendance.dart';
import 'package:myfschools/domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements IAttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;

  AttendanceRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Attendance>> getStudentAttendance(String studentId) async {
    return await remoteDataSource.fetchByStudent(studentId);
  }

  @override
  Future<List<Attendance>> getAllAttendance() async {
    return await remoteDataSource.fetchAll();
  }

  @override
  Future<List<AttendanceClassInfo>> getClasses() async {
    return await remoteDataSource.fetchClasses();
  }

  @override
  Future<List<StudentInClass>> getStudentsByClass(String classCode) async {
    return await remoteDataSource.fetchStudentsByClass(classCode);
  }

  @override
  Future<List<Attendance>> getSession(String classCode, String date) async {
    return await remoteDataSource.fetchSession(classCode, date);
  }

  @override
  Future<bool> saveBatch(List<Attendance> records) async {
    final models = records.map((r) => AttendanceModel(
      attendanceID: r.attendanceID,
      studentID: r.studentID,
      subjectCode: r.subjectCode,
      classCode: r.classCode,
      attendDate: r.attendDate,
      status: r.status,
      note: r.note,
    )).toList();
    return await remoteDataSource.saveBatch(models);
  }

  @override
  Future<bool> addAttendance(Attendance attendance) async => false;

  @override
  Future<bool> updateAttendance(Attendance attendance) async => false;

  @override
  Future<bool> deleteAttendance(int id) async => false;
}
