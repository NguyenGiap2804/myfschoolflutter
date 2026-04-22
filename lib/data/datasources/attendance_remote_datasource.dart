import 'dart:convert';
import 'package:myfschools/data/datasources/api_service.dart';
import 'package:myfschools/data/models/attendance_model.dart';

class AttendanceRemoteDataSource {
  Future<List<AttendanceModel>> fetchByStudent(String studentId) async {
    final response = await ApiService.get('/students/me/attendance');
    if (response.statusCode == 200) {
      final Map<String, dynamic> payload = jsonDecode(response.body);
      final List<dynamic> list = payload['data'] ?? [];
      return list.map((j) {
        final item = j as Map<String, dynamic>;
        return AttendanceModel(
          attendanceID: (item['attendanceId'] as num?)?.toInt() ?? 0,
          studentID: studentId,
          subjectCode: (item['subjectCode'] ?? '').toString(),
          classCode: '',
          attendDate: (item['sessionDate'] ?? '').toString(),
          status: _normalizeStatus((item['status'] ?? '').toString()),
          note: (item['note'] ?? '').toString(),
        );
      }).toList();
    }
    throw Exception('Failed to fetch attendance for student');
  }

  Future<List<AttendanceModel>> fetchAll() async {
    final response = await ApiService.get('/attendance');
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => AttendanceModel.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch all attendance');
  }

  Future<List<ClassInfoModel>> fetchClasses() async {
    final response = await ApiService.get('/attendance/classes');
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => ClassInfoModel.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch classes');
  }

  Future<List<StudentInClassModel>> fetchStudentsByClass(
    String classCode,
  ) async {
    final response = await ApiService.get(
      '/attendance/classes/$classCode/students',
    );
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => StudentInClassModel.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch students in class');
  }

  Future<List<AttendanceModel>> fetchSession(
    String classCode,
    String date,
  ) async {
    final response = await ApiService.get(
      '/attendance/classes/$classCode/session?date=$date',
    );
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => AttendanceModel.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch session');
  }

  Future<bool> saveBatch(List<AttendanceModel> records) async {
    final body = records.map((r) => r.toJson()).toList();
    final response = await ApiService.postList('/attendance/batch', body);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['status'] == 'success' || data['status'] == 'partial';
    }
    return false;
  }

  // Note: add, update, delete methods omitted for brevity but should follow the same pattern
}

String _normalizeStatus(String status) {
  switch (status.toUpperCase()) {
    case 'ABSENT':
      return 'Absent';
    case 'LATE':
      return 'Late';
    case 'EXCUSED':
      return 'Excused';
    case 'PRESENT':
    default:
      return 'Present';
  }
}
