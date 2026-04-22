import 'dart:convert';
import 'dart:io';

import 'package:myfschools/core/errors/failures.dart';
import 'package:myfschools/data/datasources/api_service.dart';

class ParentDashboardData {
  final ParentProfileData profile;
  final int unreadNotifications;
  final int pendingRequests;
  final List<ParentChildItem> children;

  const ParentDashboardData({
    required this.profile,
    required this.unreadNotifications,
    required this.pendingRequests,
    required this.children,
  });

  factory ParentDashboardData.fromJson(Map<String, dynamic> json) {
    return ParentDashboardData(
      profile: ParentProfileData.fromJson(
        json['profile'] as Map<String, dynamic>? ?? const {},
      ),
      unreadNotifications: (json['unreadNotifications'] as num?)?.toInt() ?? 0,
      pendingRequests: (json['pendingRequests'] as num?)?.toInt() ?? 0,
      children: ((json['children'] as List<dynamic>? ?? const []))
          .map((item) => ParentChildItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ParentProfileData {
  final int parentId;
  final String fullName;
  final String email;
  final String phone;

  const ParentProfileData({
    required this.parentId,
    required this.fullName,
    required this.email,
    required this.phone,
  });

  factory ParentProfileData.fromJson(Map<String, dynamic> json) {
    return ParentProfileData(
      parentId: (json['parentId'] as num?)?.toInt() ?? 0,
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
    );
  }
}

class ParentChildItem {
  final int studentId;
  final String studentCode;
  final String fullName;
  final String enrollmentStatus;
  final String relationshipType;
  final bool primary;
  final double currentGpa;
  final int absentCount;
  final bool attendanceWarning;

  const ParentChildItem({
    required this.studentId,
    required this.studentCode,
    required this.fullName,
    required this.enrollmentStatus,
    required this.relationshipType,
    required this.primary,
    required this.currentGpa,
    required this.absentCount,
    required this.attendanceWarning,
  });

  factory ParentChildItem.fromJson(Map<String, dynamic> json) {
    return ParentChildItem(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      studentCode: (json['studentCode'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      enrollmentStatus: (json['enrollmentStatus'] ?? '').toString(),
      relationshipType: (json['relationshipType'] ?? '').toString(),
      primary: json['primary'] == true,
      currentGpa: (json['currentGpa'] as num?)?.toDouble() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
      attendanceWarning: json['attendanceWarning'] == true,
    );
  }

  String get relationshipLabel {
    switch (relationshipType.toUpperCase()) {
      case 'FATHER':
        return 'Bố';
      case 'MOTHER':
        return 'Mẹ';
      case 'GUARDIAN':
        return 'Người giám hộ';
      default:
        return relationshipType;
    }
  }
}

class ParentChildOverview {
  final ParentChildItem child;
  final ParentGradeSummary gradeSummary;
  final ParentAttendanceSummary attendanceSummary;
  final List<ParentScheduleItem> todaySchedules;
  final List<ParentExamItem> upcomingExams;

  const ParentChildOverview({
    required this.child,
    required this.gradeSummary,
    required this.attendanceSummary,
    required this.todaySchedules,
    required this.upcomingExams,
  });

  factory ParentChildOverview.fromJson(Map<String, dynamic> json) {
    return ParentChildOverview(
      child: ParentChildItem.fromJson(
        json['child'] as Map<String, dynamic>? ?? const {},
      ),
      gradeSummary: ParentGradeSummary.fromJson(
        json['gradeSummary'] as Map<String, dynamic>? ?? const {},
      ),
      attendanceSummary: ParentAttendanceSummary.fromJson(
        json['attendanceSummary'] as Map<String, dynamic>? ?? const {},
      ),
      todaySchedules: ((json['todaySchedules'] as List<dynamic>? ?? const []))
          .map(
            (item) => ParentScheduleItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      upcomingExams: ((json['upcomingExams'] as List<dynamic>? ?? const []))
          .map((item) => ParentExamItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ParentGradeSummary {
  final int totalSubjects;
  final double averageScore;
  final double averageGpa;

  const ParentGradeSummary({
    required this.totalSubjects,
    required this.averageScore,
    required this.averageGpa,
  });

  factory ParentGradeSummary.fromJson(Map<String, dynamic> json) {
    return ParentGradeSummary(
      totalSubjects: (json['totalSubjects'] as num?)?.toInt() ?? 0,
      averageScore: (json['averageScore'] as num?)?.toDouble() ?? 0,
      averageGpa: (json['averageGpa'] as num?)?.toDouble() ?? 0,
    );
  }
}

class ParentAttendanceSummary {
  final int totalSessions;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;
  final double absentRate;

  const ParentAttendanceSummary({
    required this.totalSessions,
    required this.presentCount,
    required this.absentCount,
    required this.lateCount,
    required this.excusedCount,
    required this.absentRate,
  });

  factory ParentAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return ParentAttendanceSummary(
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 0,
      presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
      lateCount: (json['lateCount'] as num?)?.toInt() ?? 0,
      excusedCount: (json['excusedCount'] as num?)?.toInt() ?? 0,
      absentRate: (json['absentRate'] as num?)?.toDouble() ?? 0,
    );
  }
}

class ParentScheduleItem {
  final int scheduleId;
  final String classCode;
  final String subjectCode;
  final String subjectName;
  final int dayOfWeek;
  final int slotNo;
  final String startTime;
  final String endTime;
  final String room;

  const ParentScheduleItem({
    required this.scheduleId,
    required this.classCode,
    required this.subjectCode,
    required this.subjectName,
    required this.dayOfWeek,
    required this.slotNo,
    required this.startTime,
    required this.endTime,
    required this.room,
  });

  factory ParentScheduleItem.fromJson(Map<String, dynamic> json) {
    return ParentScheduleItem(
      scheduleId: (json['scheduleId'] as num?)?.toInt() ?? 0,
      classCode: (json['classCode'] ?? '').toString(),
      subjectCode: (json['subjectCode'] ?? '').toString(),
      subjectName: (json['subjectName'] ?? '').toString(),
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 0,
      slotNo: (json['slotNo'] as num?)?.toInt() ?? 0,
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      room: (json['room'] ?? '').toString(),
    );
  }

  String get timeRange => '${_trimTime(startTime)} - ${_trimTime(endTime)}';
}

class ParentExamItem {
  final int examId;
  final String classCode;
  final String subjectCode;
  final String subjectName;
  final String examType;
  final String examDate;
  final String startTime;
  final String endTime;
  final String room;
  final String note;

  const ParentExamItem({
    required this.examId,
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

  factory ParentExamItem.fromJson(Map<String, dynamic> json) {
    return ParentExamItem(
      examId: (json['examId'] as num?)?.toInt() ?? 0,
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

class ParentNotificationItem {
  final int notificationId;
  final String title;
  final String content;
  final String audienceType;
  final int? targetStudentId;
  final String targetStudentCode;
  final String targetStudentName;
  final String publishedAt;
  final bool read;

  const ParentNotificationItem({
    required this.notificationId,
    required this.title,
    required this.content,
    required this.audienceType,
    required this.targetStudentId,
    required this.targetStudentCode,
    required this.targetStudentName,
    required this.publishedAt,
    required this.read,
  });

  factory ParentNotificationItem.fromJson(Map<String, dynamic> json) {
    return ParentNotificationItem(
      notificationId: (json['notificationId'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      audienceType: (json['audienceType'] ?? '').toString(),
      targetStudentId: (json['targetStudentId'] as num?)?.toInt(),
      targetStudentCode: (json['targetStudentCode'] ?? '').toString(),
      targetStudentName: (json['targetStudentName'] ?? '').toString(),
      publishedAt: (json['publishedAt'] ?? '').toString(),
      read: json['read'] == true,
    );
  }

  String get targetLabel {
    if (targetStudentName.isNotEmpty) {
      return '$targetStudentName (${targetStudentCode.isEmpty ? '-' : targetStudentCode})';
    }
    return 'Thông báo chung cho phụ huynh';
  }
}

class ParentRequestUpdateItem {
  final int updateId;
  final String oldStatus;
  final String newStatus;
  final String comment;
  final String updatedAt;

  const ParentRequestUpdateItem({
    required this.updateId,
    required this.oldStatus,
    required this.newStatus,
    required this.comment,
    required this.updatedAt,
  });

  factory ParentRequestUpdateItem.fromJson(Map<String, dynamic> json) {
    return ParentRequestUpdateItem(
      updateId: (json['updateId'] as num?)?.toInt() ?? 0,
      oldStatus: (json['oldStatus'] ?? '').toString(),
      newStatus: (json['newStatus'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }
}

class ParentRequestItem {
  final int requestId;
  final int studentId;
  final String studentCode;
  final String studentName;
  final String requestType;
  final String title;
  final String content;
  final String status;
  final String submittedAt;
  final String lastUpdatedAt;
  final List<ParentRequestUpdateItem> updates;

  const ParentRequestItem({
    required this.requestId,
    required this.studentId,
    required this.studentCode,
    required this.studentName,
    required this.requestType,
    required this.title,
    required this.content,
    required this.status,
    required this.submittedAt,
    required this.lastUpdatedAt,
    required this.updates,
  });

  factory ParentRequestItem.fromJson(Map<String, dynamic> json) {
    return ParentRequestItem(
      requestId: (json['requestId'] as num?)?.toInt() ?? 0,
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      studentCode: (json['studentCode'] ?? '').toString(),
      studentName: (json['studentName'] ?? '').toString(),
      requestType: _displayRequestType((json['requestType'] ?? '').toString()),
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      status: _displayStatus((json['status'] ?? '').toString()),
      submittedAt: (json['submittedAt'] ?? '').toString(),
      lastUpdatedAt: (json['lastUpdatedAt'] ?? '').toString(),
      updates: ((json['updates'] as List<dynamic>? ?? const []))
          .map(
            (item) =>
                ParentRequestUpdateItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  String get latestComment {
    for (final update in updates) {
      if (update.comment.trim().isNotEmpty) {
        return update.comment;
      }
    }
    return '';
  }
}

class ParentPortalController {
  Future<Result<ParentDashboardData, Failure>> fetchDashboard() async {
    return _fetchObject(
      '/parents/me/dashboard',
      ParentDashboardData.fromJson,
      fallback: 'Không thể tải tổng quan phụ huynh.',
    );
  }

  Future<Result<List<ParentChildItem>, Failure>> fetchChildren() async {
    return _fetchList(
      '/parents/me/children',
      ParentChildItem.fromJson,
      fallback: 'Không thể tải danh sách học sinh.',
    );
  }

  Future<Result<ParentChildOverview, Failure>> fetchChildOverview(
    int studentId,
  ) async {
    return _fetchObject(
      '/parents/me/children/$studentId/overview',
      ParentChildOverview.fromJson,
      fallback: 'Không thể tải tổng quan của học sinh.',
    );
  }

  Future<Result<List<ParentNotificationItem>, Failure>>
  fetchNotifications() async {
    return _fetchList(
      '/parents/me/notifications',
      ParentNotificationItem.fromJson,
      fallback: 'Không thể tải thông báo phụ huynh.',
    );
  }

  Future<Result<void, Failure>> markNotificationRead(int notificationId) async {
    try {
      final response = await ApiService.post(
        '/parents/me/notifications/$notificationId/read',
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

  Future<Result<List<ParentRequestItem>, Failure>> fetchRequests() async {
    return _fetchList(
      '/parents/me/requests',
      ParentRequestItem.fromJson,
      fallback: 'Không thể tải danh sách đơn từ.',
    );
  }

  Future<Result<ParentRequestItem, Failure>> createRequest({
    required int studentId,
    required String requestType,
    required String title,
    required String content,
  }) async {
    try {
      final response = await ApiService.post('/parents/me/requests', {
        'studentId': studentId,
        'requestType': _requestTypeCode(requestType),
        'title': title,
        'content': content,
      });

      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }

      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(
            _extractMessage(decoded.data, 'Không thể gửi đơn cho học sinh.'),
          ),
        );
      }

      final data = decoded.data['data'];
      if (data is! Map<String, dynamic>) {
        return const Result.failure(
          ParseFailure('Phản hồi tạo đơn của phụ huynh không hợp lệ.'),
        );
      }

      return Result.success(ParentRequestItem.fromJson(data));
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ.'),
      );
    } catch (error) {
      return Result.failure(
        GenericFailure('Có lỗi khi gửi đơn của phụ huynh: $error'),
      );
    }
  }

  Future<Result<T, Failure>> _fetchObject<T>(
    String endpoint,
    T Function(Map<String, dynamic>) parser, {
    required String fallback,
  }) async {
    try {
      final response = await ApiService.get(endpoint);
      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }
      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(_extractMessage(decoded.data, fallback)),
        );
      }
      final data = decoded.data['data'];
      if (data is! Map<String, dynamic>) {
        return Result.failure(ParseFailure('$fallback Dữ liệu không hợp lệ.'));
      }
      return Result.success(parser(data));
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ.'),
      );
    } catch (error) {
      return Result.failure(GenericFailure('$fallback $error'));
    }
  }

  Future<Result<List<T>, Failure>> _fetchList<T>(
    String endpoint,
    T Function(Map<String, dynamic>) parser, {
    required String fallback,
  }) async {
    try {
      final response = await ApiService.get(endpoint);
      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }
      if (response.statusCode != 200) {
        return Result.failure(
          ServerFailure(_extractMessage(decoded.data, fallback)),
        );
      }
      final data = decoded.data['data'];
      if (data is! List<dynamic>) {
        return Result.failure(ParseFailure('$fallback Dữ liệu không hợp lệ.'));
      }
      return Result.success(
        data.map((item) => parser(item as Map<String, dynamic>)).toList(),
      );
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ.'),
      );
    } catch (error) {
      return Result.failure(GenericFailure('$fallback $error'));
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
}

String _trimTime(String value) {
  return value.length >= 5 ? value.substring(0, 5) : value;
}

String _displayRequestType(String code) {
  switch (code.toUpperCase()) {
    case 'LEAVE':
      return 'Xin nghỉ phép';
    case 'EXAM_DELAY':
      return 'Hoãn thi';
    case 'GRADE_REVIEW':
      return 'Phúc khảo điểm';
    default:
      return 'Khác';
  }
}

String _requestTypeCode(String label) {
  switch (label) {
    case 'Xin nghỉ phép':
      return 'LEAVE';
    case 'Hoãn thi':
      return 'EXAM_DELAY';
    case 'Phúc khảo điểm':
      return 'GRADE_REVIEW';
    default:
      return 'OTHER';
  }
}

String _displayStatus(String status) {
  switch (status.toUpperCase()) {
    case 'APPROVED':
      return 'Đã duyệt';
    case 'REJECTED':
      return 'Từ chối';
    case 'IN_PROGRESS':
      return 'Đang xử lý';
    case 'PENDING':
    default:
      return 'Chờ duyệt';
  }
}
