import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myfschools/presentation/pages/fpt_sign_in_screen.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Xử lý khi Token hết hạn / 401
  static Future<void> _handleUnauthorized() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Xóa token cũ
    
    final context = navigatorKey.currentContext; // Lấy context toàn cục
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.')),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const FptSignInScreen()),
        (route) => false,
      );
    }
  }

  // Lấy JWT token đã lưu
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // Phương thức chung GET có kẹp Token
  static Future<http.Response> get(String endpoint) async {
    return _sendRequest('GET', endpoint, null);
  }

  // Phương thức chung POST
  static Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    return _sendRequest('POST', endpoint, body);
  }

  // Phương thức POST với List body (dùng cho batch)
  static Future<http.Response> postList(String endpoint, List<dynamic> bodyList) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    try {
      final response = await http.post(url, headers: headers, body: jsonEncode(bodyList));
      if (response.statusCode == 401 || response.statusCode == 403) {
        await _handleUnauthorized();
      }
      return response;
    } catch (e) {
      print('[ApiService] POST(list) $url - LỖI MẠNG: $e');
      rethrow;
    }
  }

  // Phương thức chung PUT
  static Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    return _sendRequest('PUT', endpoint, body);
  }

  // Phương thức chung DELETE
  static Future<http.Response> delete(String endpoint) async {
    return _sendRequest('DELETE', endpoint, null);
  }

  // Hàm private lo việc nạp Headers + Token
  static Future<http.Response> _sendRequest(String method, String endpoint, Map<String, dynamic>? body) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl$endpoint');
    
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      http.Response response;
      if (method == 'GET') {
        response = await http.get(url, headers: headers);
      } else if (method == 'POST') {
        response = await http.post(url, headers: headers, body: jsonEncode(body));
      } else if (method == 'PUT') {
        response = await http.put(url, headers: headers, body: jsonEncode(body));
      } else if (method == 'DELETE') {
        response = await http.delete(url, headers: headers);
      } else {
        throw Exception('Unsupported HTTP method');
      }

      // [AUDIT C4] Xử lý 401 tập trung
      if (response.statusCode == 401 || response.statusCode == 403) {
        await _handleUnauthorized();
      }

      return response;
    } catch (e) {
      print('[ApiService] $method $url - LỖI MẠNG: $e');
      rethrow;
    }
  }
}
