// ============================================================
// FILE: lib/controllers/grade_controller.dart
// MỤC ĐÍCH: Cầu nối giữa Flutter App (Dart) và Spring Boot Backend.
//           Gửi request HTTP, nhận dữ liệu JSON, và trả về cho UI.
// QUAN TRỌNG: File này KHÔNG liên quan đến sqflite hay DatabaseHelper.
//             sqflite vẫn chạy bình thường cho các tính năng khác.
//
//   CẬP NHẬT: Đổi URL từ Servlet sang Spring Boot REST API.
//   ┌──────────────────────────────────────────────────────────┐
//   │ CŨ (Servlet):                                           │
//   │  /GradeWebApp/GradeController?action=api_list           │
//   │ MỚI (Spring Boot):                                      │
//   │  /api/grades                                            │
//   └──────────────────────────────────────────────────────────┘
// ============================================================

import 'dart:convert'; // Dart SDK giải mã/mã hoá JSON
import 'package:myfschools/data/datasources/api_service.dart'; // Sử dụng ApiService để có kèm Header Token

import 'package:myfschools/domain/entities/grade.dart';

// ----------- CONTROLLER: Xử lý toàn bộ giao tiếp HTTP -----------
class GradeController {
  // ==================================================================

  // --- 1. LẤY DANH SÁCH (GET /api/grades) ---
  //     → GradeController.java: @GetMapping getAllGrades()
  Future<List<Grade>> fetchAllGrades() async {
    try {
      final response = await ApiService.get('/grades');

      if (response.statusCode == 200) {
        // Spring Boot trả về JSON Array: [{"gradeID":1,...}, ...]
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => Grade.fromJson(json)).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Cannot connect to Spring Boot Backend: $e');
    }
  }

  // --- 1.1 LẤY DANH SÁCH PHÂN TRANG (GET /api/grades/paged?page=1&size=20) ---
  Future<Map<String, dynamic>> fetchPagedGrades({
    int page = 1,
    int size = 20,
  }) async {
    try {
      final response = await ApiService.get(
        '/grades/paged?page=$page&size=$size',
      );

      if (response.statusCode == 200) {
        // Trả về dạng Map: { data: [...], currentPage: 1, totalPages: 5, totalItems: 100 }
        final Map<String, dynamic> jsonMap = jsonDecode(response.body);
        final List<dynamic> jsonList = jsonMap['data'];
        final List<Grade> grades = jsonList
            .map((json) => Grade.fromJson(json))
            .toList();

        return {
          'data': grades,
          'currentPage': jsonMap['currentPage'],
          'totalPages': jsonMap['totalPages'],
          'totalItems': jsonMap['totalItems'],
        };
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Cannot fetch paged grades: $e');
    }
  }

  // --- 2. THÊM MỚI (POST /api/grades + JSON body) ---
  Future<bool> addGrade(Grade grade) async {
    try {
      final response = await ApiService.post('/grades', grade.toJson());

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // --- 3. CẬP NHẬT (PUT /api/grades/{id} + JSON body) ---
  Future<bool> updateGrade(Grade grade) async {
    try {
      final response = await ApiService.put(
        '/grades/${grade.gradeID}',
        grade.toJson(),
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

  // --- 4. XÓA (DELETE /api/grades/{id}) ---
  //     → GradeController.java: @DeleteMapping("/{id}") deleteGrade(...)
  Future<bool> deleteGrade(int gradeID) async {
    try {
      final response = await ApiService.delete('/grades/$gradeID');
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      throw Exception('Delete grade failed: $e');
    }
  }

  // --- 6. LẤY ĐIỂM THEO STUDENT ID (GET /api/grades/student/{studentId}) ---
  Future<List<Grade>> fetchGradesByStudent(String studentId) async {
    try {
      final response = await ApiService.get('/students/me/grades');

      if (response.statusCode == 200) {
        final Map<String, dynamic> payload = jsonDecode(response.body);
        final List<dynamic> jsonList = payload['data'] ?? [];
        return jsonList.map((json) {
          final Map<String, dynamic> item = json as Map<String, dynamic>;
          final termCode = (item['termCode'] ?? '').toString();
          return Grade(
            gradeID: (item['classId'] as num?)?.toInt() ?? 0,
            studentID: studentId,
            subjectCode: (item['subjectCode'] ?? '').toString(),
            semester: _semesterFromTerm(termCode),
            academicYear: _academicYearFromTerm(termCode),
            score: (item['averageScore'] as num?)?.toDouble() ?? 0,
            letterGrade: item['letterGrade']?.toString(),
            gpa: (item['gpaValue'] as num?)?.toDouble() ?? 0,
            teacherRemarks: item['teacherRemark']?.toString(),
          );
        }).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Cannot fetch grades: $e');
    }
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
