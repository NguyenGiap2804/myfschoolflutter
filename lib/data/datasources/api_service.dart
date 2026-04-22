import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myfschools/core/config/app_config.dart';
import 'package:myfschools/presentation/pages/fpt_sign_in_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = AppConfig.apiBaseUrl;
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static Future<void> _handleUnauthorized() async {
    final navigator = navigatorKey.currentState;
    final messenger = scaffoldMessengerKey.currentState;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    messenger?.showSnackBar(
      const SnackBar(
        content: Text(
          'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.',
        ),
      ),
    );

    navigator?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const FptSignInScreen()),
      (route) => false,
    );
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<http.Response> get(String endpoint) async {
    return _sendRequest('GET', endpoint, null);
  }

  static Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest('POST', endpoint, body);
  }

  static Future<http.Response> postList(
    String endpoint,
    List<dynamic> bodyList,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(bodyList),
      );
      if (response.statusCode == 401 || response.statusCode == 403) {
        await _handleUnauthorized();
      }
      return response;
    } catch (error) {
      debugPrint('[ApiService] POST(list) $url - network error: $error');
      rethrow;
    }
  }

  static Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest('PUT', endpoint, body);
  }

  static Future<http.Response> delete(String endpoint) async {
    return _sendRequest('DELETE', endpoint, null);
  }

  static Future<http.Response> _sendRequest(
    String method,
    String endpoint,
    Map<String, dynamic>? body,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl$endpoint');

    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      late final http.Response response;

      switch (method) {
        case 'GET':
          response = await http.get(url, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            url,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case 'PUT':
          response = await http.put(
            url,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _handleUnauthorized();
      }

      return response;
    } catch (error) {
      debugPrint('[ApiService] $method $url - network error: $error');
      rethrow;
    }
  }
}
