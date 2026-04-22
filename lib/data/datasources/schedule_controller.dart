import 'dart:convert';
import 'package:myfschools/data/datasources/api_service.dart';

class ScheduleItem {
  final int scheduleID;
  final String studentID;
  final String classCode;
  final String subjectCode;
  final String subjectName;
  final int dayOfWeek; // 2-7
  final int slot; // 1-4
  final String room;
  final String teacher;
  final String startTime;
  final String endTime;
  final String semester;
  final String academicYear;

  ScheduleItem({
    required this.scheduleID,
    required this.studentID,
    this.classCode = '',
    required this.subjectCode,
    this.subjectName = '',
    required this.dayOfWeek,
    required this.slot,
    required this.room,
    this.teacher = '',
    this.startTime = '',
    this.endTime = '',
    this.semester = 'Spring',
    this.academicYear = '2025-2026',
  });

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      scheduleID: json['scheduleID'] ?? 0,
      studentID: json['studentID'] ?? '',
      classCode: json['classCode'] ?? '',
      subjectCode: json['subjectCode'] ?? '',
      subjectName: json['subjectName'] ?? '',
      dayOfWeek: json['dayOfWeek'] ?? 2,
      slot: json['slot'] ?? 1,
      room: json['room'] ?? '',
      teacher: json['teacher'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      semester: json['semester'] ?? 'Spring',
      academicYear: json['academicYear'] ?? '2025-2026',
    );
  }

  Map<String, dynamic> toJson() => {
    'studentID': studentID,
    'classCode': classCode,
    'subjectCode': subjectCode,
    'dayOfWeek': dayOfWeek,
    'slot': slot,
    'room': room,
    'teacher': teacher,
    'startTime': startTime,
    'endTime': endTime,
    'semester': semester,
    'academicYear': academicYear,
  };

  String get slotTime {
    if (startTime.isNotEmpty && endTime.isNotEmpty) {
      final start = startTime.length >= 5
          ? startTime.substring(0, 5)
          : startTime;
      final end = endTime.length >= 5 ? endTime.substring(0, 5) : endTime;
      return '$start - $end';
    }
    switch (slot) {
      case 1:
        return '7:30 - 9:50';
      case 2:
        return '10:00 - 12:20';
      case 3:
        return '12:50 - 15:10';
      case 4:
        return '15:20 - 17:40';
      default:
        return '';
    }
  }

  String get dayName {
    switch (dayOfWeek) {
      case 2:
        return 'Thứ 2';
      case 3:
        return 'Thứ 3';
      case 4:
        return 'Thứ 4';
      case 5:
        return 'Thứ 5';
      case 6:
        return 'Thứ 6';
      case 7:
        return 'Thứ 7';
      default:
        return '';
    }
  }
}

class SubjectItem {
  final String subjectCode;
  final String subjectName;
  final int semester;

  SubjectItem({
    required this.subjectCode,
    required this.subjectName,
    required this.semester,
  });

  factory SubjectItem.fromJson(Map<String, dynamic> json) => SubjectItem(
    subjectCode: json['SubjectCode'] ?? json['subjectCode'] ?? '',
    subjectName: json['SubjectName'] ?? json['subjectName'] ?? '',
    semester: json['Semester'] ?? json['semester'] ?? 0,
  );
}

class ScheduleController {
  // Lấy lịch theo SV
  Future<List<ScheduleItem>> fetchByStudent(String studentId) async {
    final response = await ApiService.get('/students/me/schedules');
    if (response.statusCode == 200) {
      final Map<String, dynamic> payload = jsonDecode(response.body);
      final List<dynamic> list = payload['data'] ?? [];
      return list.map((j) {
        final item = j as Map<String, dynamic>;
        final termCode = (item['termCode'] ?? '').toString();
        return ScheduleItem(
          scheduleID: (item['scheduleId'] as num?)?.toInt() ?? 0,
          studentID: studentId,
          classCode: (item['classCode'] ?? '').toString(),
          subjectCode: (item['subjectCode'] ?? '').toString(),
          subjectName: (item['subjectName'] ?? '').toString(),
          dayOfWeek: (item['dayOfWeek'] as num?)?.toInt() ?? 2,
          slot: (item['slotNo'] as num?)?.toInt() ?? 1,
          room: (item['room'] ?? '').toString(),
          teacher: (item['classCode'] ?? '').toString(),
          startTime: (item['startTime'] ?? '').toString(),
          endTime: (item['endTime'] ?? '').toString(),
          semester: _semesterFromTerm(termCode),
          academicYear: _academicYearFromTerm(termCode),
        );
      }).toList();
    }
    throw Exception('Error ${response.statusCode}');
  }

  // Lấy tất cả (Admin)
  Future<List<ScheduleItem>> fetchAll() async {
    final response = await ApiService.get('/schedule');
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => ScheduleItem.fromJson(j)).toList();
    }
    throw Exception('Error ${response.statusCode}');
  }

  // Thêm
  Future<bool> add(ScheduleItem item) async {
    final response = await ApiService.post('/schedule', item.toJson());
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['status'] == 'success';
    }
    return false;
  }

  // Sửa
  Future<bool> update(ScheduleItem item) async {
    final response = await ApiService.put(
      '/schedule/${item.scheduleID}',
      item.toJson(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['status'] == 'success';
    }
    return false;
  }

  // Xóa
  Future<bool> delete(int id) async {
    final response = await ApiService.delete('/schedule/$id');
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['status'] == 'success';
    }
    return false;
  }

  // Lấy danh sách subjects (dropdown)
  Future<List<SubjectItem>> fetchSubjects() async {
    final response = await ApiService.get('/schedule/subjects');
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => SubjectItem.fromJson(j)).toList();
    }
    throw Exception('Error ${response.statusCode}');
  }

  String _semesterFromTerm(String termCode) {
    final normalized = termCode.toUpperCase();
    if (normalized.contains('SPRING')) return 'Spring';
    if (normalized.contains('SUMMER')) return 'Summer';
    if (normalized.contains('FALL')) return 'Fall';
    return termCode;
  }

  String _academicYearFromTerm(String termCode) {
    final parts = termCode.split('-');
    return parts.isNotEmpty ? parts.first : termCode;
  }
}
