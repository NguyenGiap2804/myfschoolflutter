import 'dart:convert';
import 'package:myfschools/data/datasources/api_service.dart';

class RequestUpdateModel {
  final int updateID;
  final String oldStatus;
  final String newStatus;
  final String comment;
  final String updatedAt;

  const RequestUpdateModel({
    required this.updateID,
    required this.oldStatus,
    required this.newStatus,
    required this.comment,
    required this.updatedAt,
  });

  factory RequestUpdateModel.fromJson(Map<String, dynamic> json) {
    return RequestUpdateModel(
      updateID: (json['updateId'] as num?)?.toInt() ?? 0,
      oldStatus: (json['oldStatus'] ?? '').toString(),
      newStatus: (json['newStatus'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }
}

class RequestModel {
  final int requestID;
  final String studentID;
  final String topic;
  final String title;
  final String content;
  final String status;
  final String? adminResponse;
  final String createdAt;
  final List<RequestUpdateModel> updates;

  RequestModel({
    required this.requestID,
    required this.studentID,
    required this.topic,
    required this.title,
    required this.content,
    required this.status,
    this.adminResponse,
    required this.createdAt,
    this.updates = const [],
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    final updates = ((json['updates'] as List<dynamic>? ?? const []))
        .map(
          (item) => RequestUpdateModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    final latestComment = updates
        .firstWhere(
          (item) => item.comment.trim().isNotEmpty,
          orElse: () => const RequestUpdateModel(
            updateID: 0,
            oldStatus: '',
            newStatus: '',
            comment: '',
            updatedAt: '',
          ),
        )
        .comment;

    return RequestModel(
      requestID:
          ((json['requestId'] ?? json['requestID']) as num?)?.toInt() ?? 0,
      studentID: (json['studentID'] ?? '').toString(),
      topic: _displayTopic(
        (json['requestType'] ?? json['topic'] ?? '').toString(),
      ),
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      status: _displayStatus((json['status'] ?? 'PENDING').toString()),
      adminResponse: latestComment.isEmpty ? null : latestComment,
      createdAt: (json['submittedAt'] ?? json['createdAt'] ?? '').toString(),
      updates: updates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'requestType': _requestTypeCode(topic),
      'title': title,
      'content': content,
    };
  }
}

class RequestController {
  Future<List<RequestModel>> fetchAllRequests() async {
    try {
      final response = await ApiService.get('/students/me/requests');
      if (response.statusCode == 200) {
        final Map<String, dynamic> payload = jsonDecode(response.body);
        final List<dynamic> jsonList = payload['data'] ?? [];
        return jsonList.map((json) => RequestModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<RequestModel>> fetchRequestsByStudent(String studentId) async {
    try {
      final response = await ApiService.get('/students/me/requests');
      if (response.statusCode == 200) {
        final Map<String, dynamic> payload = jsonDecode(response.body);
        final List<dynamic> jsonList = payload['data'] ?? [];
        return jsonList.map((json) => RequestModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> sendRequest(RequestModel request) async {
    try {
      final response = await ApiService.post(
        '/students/me/requests',
        request.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> processRequest(
    int requestId,
    String status,
    String adminResponse,
  ) async {
    try {
      final data = {'status': status, 'adminResponse': adminResponse};
      final response = await ApiService.put(
        '/requests/$requestId/process',
        data,
      );
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

String _requestTypeCode(String topic) {
  switch (topic) {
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

String _displayTopic(String code) {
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
