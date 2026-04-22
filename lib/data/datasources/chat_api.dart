import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:myfschools/data/datasources/api_service.dart';

class ChatApi {
  static Future<List<dynamic>> getConversations(int userId) async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/chat/conversations?userId=$userId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }

  static Future<List<dynamic>> getMessages(int conversationId) async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/chat/conversations/$conversationId/messages'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }

  static Future<dynamic> getOrCreateConversation(int parentId, int teacherId, String studentId) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/chat/conversations'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'parentUserID': parentId,
        'teacherUserID': teacherId,
        'studentID': studentId,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }
}
