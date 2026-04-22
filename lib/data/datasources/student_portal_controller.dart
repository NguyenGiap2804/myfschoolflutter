import 'dart:convert';
import 'dart:io';

import 'package:myfschools/core/errors/failures.dart';
import 'package:myfschools/data/datasources/api_service.dart';
import 'package:myfschools/domain/entities/grade.dart';

class StudentDashboardData {
  final String studentCode;
  final double currentGpa;
  final int absentCount;
  final int unreadNotifications;
  final int pendingRequests;
  final List<StudentSchedulePreview> todaySchedules;
  final List<StudentExamPreview> upcomingExams;

  const StudentDashboardData({
    required this.studentCode,
    required this.currentGpa,
    required this.absentCount,
    required this.unreadNotifications,
    required this.pendingRequests,
    required this.todaySchedules,
    required this.upcomingExams,
  });

  factory StudentDashboardData.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>? ?? const {};

    return StudentDashboardData(
      studentCode: (profile['studentCode'] ?? '').toString(),
      currentGpa: (json['currentGpa'] as num?)?.toDouble() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
      unreadNotifications: (json['unreadNotifications'] as num?)?.toInt() ?? 0,
      pendingRequests: (json['pendingRequests'] as num?)?.toInt() ?? 0,
      todaySchedules: ((json['todaySchedules'] as List<dynamic>? ?? const []))
          .map(
            (item) =>
                StudentSchedulePreview.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      upcomingExams: ((json['upcomingExams'] as List<dynamic>? ?? const []))
          .map(
            (item) => StudentExamPreview.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class StudentSchedulePreview {
  final String classCode;
  final String subjectCode;
  final String subjectName;
  final int slotNo;
  final String startTime;
  final String endTime;
  final String room;

  const StudentSchedulePreview({
    required this.classCode,
    required this.subjectCode,
    required this.subjectName,
    required this.slotNo,
    required this.startTime,
    required this.endTime,
    required this.room,
  });

  factory StudentSchedulePreview.fromJson(Map<String, dynamic> json) {
    return StudentSchedulePreview(
      classCode: (json['classCode'] ?? '').toString(),
      subjectCode: (json['subjectCode'] ?? '').toString(),
      subjectName: (json['subjectName'] ?? '').toString(),
      slotNo: (json['slotNo'] as num?)?.toInt() ?? 0,
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      room: (json['room'] ?? '').toString(),
    );
  }

  String get timeRange => '${_trimTime(startTime)} - ${_trimTime(endTime)}';
}

class StudentExamPreview {
  final String classCode;
  final String subjectCode;
  final String subjectName;
  final String examType;
  final String examDate;
  final String startTime;
  final String endTime;
  final String room;
  final String note;

  const StudentExamPreview({
    required this.classCode,
    required this.subjectCode,
    required this.subjectName,
    required this.examType,
    required this.examDate,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.note,
  });

  factory StudentExamPreview.fromJson(Map<String, dynamic> json) {
    return StudentExamPreview(
      classCode: (json['classCode'] ?? '').toString(),
      subjectCode: (json['subjectCode'] ?? '').toString(),
      subjectName: (json['subjectName'] ?? '').toString(),
      examType: (json['examType'] ?? '').toString(),
      examDate: (json['examDate'] ?? '').toString(),
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      room: (json['room'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
    );
  }

  String get timeRange => '${_trimTime(startTime)} - ${_trimTime(endTime)}';
}

class StudentNotificationItem {
  final int notificationId;
  final String title;
  final String content;
  final String audienceType;
  final String publishedAt;
  final bool read;

  const StudentNotificationItem({
    required this.notificationId,
    required this.title,
    required this.content,
    required this.audienceType,
    required this.publishedAt,
    required this.read,
  });

  factory StudentNotificationItem.fromJson(Map<String, dynamic> json) {
    return StudentNotificationItem(
      notificationId: (json['notificationId'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      audienceType: (json['audienceType'] ?? '').toString(),
      publishedAt: (json['publishedAt'] ?? '').toString(),
      read: json['read'] == true,
    );
  }
}

class StudentPortalController {
  Future<Result<List<Grade>, Failure>> fetchGrades() async {
    try {
      final response = await ApiService.get('/students/me/grades');
      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }

      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(_extractMessage(decoded.data, 'Khong the tai bang diem.')),
        );
      }

      final data = decoded.data['data'];
      if (data is! List<dynamic>) {
        return const Result.failure(
          ParseFailure('Danh sach diem tu may chu khong hop le.'),
        );
      }

      return Result.success(
        data.map((item) {
          final json = item as Map<String, dynamic>;
          final termCode = (json['termCode'] ?? '').toString();
          return Grade(
            gradeID: (json['classId'] as num?)?.toInt() ?? 0,
            studentID: '',
            subjectCode: (json['subjectCode'] ?? '').toString(),
            semester: _semesterFromTerm(termCode),
            academicYear: _academicYearFromTerm(termCode),
            score: (json['averageScore'] as num?)?.toDouble() ?? 0,
            letterGrade: json['letterGrade']?.toString(),
            gpa: (json['gpaValue'] as num?)?.toDouble() ?? 0,
            teacherRemarks: json['teacherRemark']?.toString(),
          );
        }).toList(),
      );
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Khong the ket noi toi may chu.'),
      );
    } catch (error) {
      return Result.failure(
        GenericFailure('Co loi khi tai bang diem: $error'),
      );
    }
  }

  Future<Result<StudentDashboardData, Failure>> fetchDashboard() async {
    try {
      final response = await ApiService.get('/students/me/dashboard');
      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }

      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(
            _extractMessage(decoded.data, 'Không thể tải dashboard.'),
          ),
        );
      }

      final data = decoded.data['data'];
      if (data is! Map<String, dynamic>) {
        return const Result.failure(
          ParseFailure('Dữ liệu dashboard từ máy chủ không hợp lệ.'),
        );
      }

      return Result.success(StudentDashboardData.fromJson(data));
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ.'),
      );
    } catch (error) {
      return Result.failure(GenericFailure('Có lỗi khi tải dashboard: $error'));
    }
  }

  Future<Result<List<StudentNotificationItem>, Failure>>
  fetchNotifications() async {
    try {
      final response = await ApiService.get('/students/me/notifications');
      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }

      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(
            _extractMessage(decoded.data, 'Không thể tải thông báo.'),
          ),
        );
      }

      final data = decoded.data['data'];
      if (data is! List<dynamic>) {
        return const Result.failure(
          ParseFailure('Danh sách thông báo không đúng định dạng.'),
        );
      }

      return Result.success(
        data
            .map(
              (item) => StudentNotificationItem.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList(),
      );
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ.'),
      );
    } catch (error) {
      return Result.failure(GenericFailure('Có lỗi khi tải thông báo: $error'));
    }
  }

  Future<Result<void, Failure>> markNotificationRead(int notificationId) async {
    try {
      final response = await ApiService.post(
        '/students/me/notifications/$notificationId/read',
        const {},
      );
      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }

      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(
            _extractMessage(
              decoded.data,
              'Không thể cập nhật trạng thái thông báo.',
            ),
          ),
        );
      }

      return const Result.success(null);
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ.'),
      );
    } catch (error) {
      return Result.failure(
        GenericFailure('Có lỗi khi cập nhật thông báo: $error'),
      );
    }
  }

  Result<Map<String, dynamic>, Failure> _decodeResponse(String body) {
    if (body.isEmpty) {
      return const Result.failure(
        ParseFailure('Phản hồi từ máy chủ đang rỗng.'),
      );
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return Result.success(decoded);
      }
      return const Result.failure(
        ParseFailure('Phản hồi không phải JSON object hợp lệ.'),
      );
    } catch (error) {
      return Result.failure(
        ParseFailure('Không thể đọc dữ liệu phản hồi: $error'),
      );
    }
  }

  String _extractMessage(Map<String, dynamic> payload, String fallback) {
    final message = payload['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }
    return fallback;
  }

  String _semesterFromTerm(String termCode) {
    final normalized = termCode.toUpperCase();
    if (normalized.contains('SPRING')) {
      return 'Spring';
    }
    if (normalized.contains('SUMMER')) {
      return 'Summer';
    }
    if (normalized.contains('FALL')) {
      return 'Fall';
    }
    return termCode;
  }

  String _academicYearFromTerm(String termCode) {
    final parts = termCode.split('-');
    if (parts.length >= 2) {
      return parts.first;
    }
    return termCode;
  }
}

String _trimTime(String value) {
  return value.length >= 5 ? value.substring(0, 5) : value;
}
