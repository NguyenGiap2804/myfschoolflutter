import 'dart:convert';
import 'package:myfschools/data/datasources/api_service.dart';
import 'package:myfschools/domain/entities/exam_schedule.dart';

class ExamController {
  // Lấy tất cả lịch thi (Admin)
  Future<List<ExamScheduleModel>> fetchAllExams() async {
    try {
      final response = await ApiService.get('/exam-schedule');
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList
            .map((json) => ExamScheduleModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Cannot fetch exams: $e');
    }
  }

  // Lấy lịch thi theo email (Student)
  Future<List<ExamScheduleModel>> fetchExamsByEmail(String email) async {
    return fetchMyExams();
  }

  Future<List<ExamScheduleModel>> fetchMyExams() async {
    try {
      final response = await ApiService.get('/students/me/exams');
      if (response.statusCode == 200) {
        final Map<String, dynamic> payload = jsonDecode(response.body);
        final List<dynamic> jsonList = payload['data'] ?? [];
        return jsonList.map((json) {
          final item = json as Map<String, dynamic>;
          final start = (item['startTime'] ?? '').toString();
          final end = (item['endTime'] ?? '').toString();
          return ExamScheduleModel(
            examID: (item['examId'] as num?)?.toInt() ?? 0,
            userEmail: '',
            subjectCode: (item['subjectCode'] ?? '').toString(),
            subjectName: (item['subjectName'] ?? '').toString(),
            examDate: (item['examDate'] ?? '').toString(),
            examTime: '${_trimTime(start)} - ${_trimTime(end)}',
            room: (item['room'] ?? '').toString(),
            examFormat: (item['examType'] ?? '').toString(),
          );
        }).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Cannot fetch exams: $e');
    }
  }

  // Thêm mới
  Future<bool> addExam(ExamScheduleModel exam) async {
    try {
      final response = await ApiService.post('/exam-schedule', exam.toJson());
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Cập nhật
  Future<bool> updateExam(ExamScheduleModel exam) async {
    try {
      final response = await ApiService.put(
        '/exam-schedule/${exam.examID}',
        exam.toJson(),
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

  // Xóa
  Future<bool> deleteExam(int examID) async {
    try {
      final response = await ApiService.delete('/exam-schedule/$examID');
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

String _trimTime(String value) {
  return value.length >= 5 ? value.substring(0, 5) : value;
}
