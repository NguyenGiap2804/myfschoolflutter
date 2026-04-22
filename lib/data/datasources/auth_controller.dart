import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:myfschools/core/errors/failures.dart';
import 'package:myfschools/data/datasources/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  final String userId;
  final String username;
  final String fullName;
  final String email;
  final String phone;
  final String activeRole;
  final List<String> roles;
  final String accessToken;
  final String refreshToken;
  final String? studentId;
  final String? studentCode;
  final String? parentId;
  final bool rememberMe;

  const AuthSession({
    required this.userId,
    required this.username,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.activeRole,
    required this.roles,
    required this.accessToken,
    required this.refreshToken,
    required this.rememberMe,
    this.studentId,
    this.studentCode,
    this.parentId,
  });

  bool get isAdmin => roles.contains('ADMIN');
  bool get isStudent => roles.contains('STUDENT');
  bool get isParent => roles.contains('PARENT');
  bool get hasMultipleMobileRoles => mobileRoles.length > 1;

  List<String> get mobileRoles => [
    if (isStudent) 'STUDENT',
    if (isParent) 'PARENT',
  ];

  String get studentReference => studentCode ?? studentId ?? '';

  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    String? activeRole,
    bool? rememberMe,
  }) {
    return AuthSession(
      userId: userId,
      username: username,
      fullName: fullName,
      email: email,
      phone: phone,
      activeRole: activeRole ?? this.activeRole,
      roles: roles,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      rememberMe: rememberMe ?? this.rememberMe,
      studentId: studentId,
      studentCode: studentCode,
      parentId: parentId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'activeRole': activeRole,
      'roles': roles,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'rememberMe': rememberMe,
      'studentId': studentId,
      'studentCode': studentCode,
      'parentId': parentId,
    };
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      userId: (json['userId'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      activeRole: (json['activeRole'] ?? '').toString().toUpperCase(),
      roles: ((json['roles'] as List<dynamic>? ?? const []))
          .map((role) => role.toString().toUpperCase())
          .toList(),
      accessToken: (json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString(),
      rememberMe: json['rememberMe'] == true,
      studentId: json['studentId']?.toString(),
      studentCode: json['studentCode']?.toString(),
      parentId: json['parentId']?.toString(),
    );
  }
}

class AuthController {
  static const _accessTokenKey = 'jwt_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _sessionKey = 'auth_session';
  static const _rememberMeKey = 'remember_me';

  static String get _authBase => '${ApiService.baseUrl}/auth';

  Future<Result<AuthSession, Failure>> login(
    String username,
    String password, {
    required bool rememberMe,
    String? selectedRole,
  }) async {
    final response = await _sendJsonRequest(
      'POST',
      '$_authBase/login',
      body: {
        'username': username,
        'password': password,
        if (selectedRole != null && selectedRole.isNotEmpty)
          'selectedRole': selectedRole,
      },
    );

    if (response.isFailure) {
      return Result.failure(response.error);
    }

    final session = _parseAuthSession(response.data, rememberMe: rememberMe);
    if (session.isFailure) {
      return Result.failure(session.error);
    }

    await _saveSession(session.data);
    return Result.success(session.data);
  }

  Future<Result<AuthSession, Failure>> selectRole(String roleCode) async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);
    final rememberMe = prefs.getBool(_rememberMeKey) ?? true;

    if (refreshToken == null || refreshToken.isEmpty) {
      return const Result.failure(
        AuthFailure(
          'Phiên đăng nhập không còn hợp lệ. Vui lòng đăng nhập lại.',
        ),
      );
    }

    final response = await _sendJsonRequest(
      'POST',
      '$_authBase/select-role',
      body: {'refreshToken': refreshToken, 'roleCode': roleCode},
    );

    if (response.isFailure) {
      return Result.failure(response.error);
    }

    final session = _parseAuthSession(response.data, rememberMe: rememberMe);
    if (session.isFailure) {
      return Result.failure(session.error);
    }

    await _saveSession(session.data);
    return Result.success(session.data);
  }

  Future<Result<AuthSession, Failure>> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberMeKey) ?? true;
    final storedSession = prefs.getString(_sessionKey);

    if (!rememberMe) {
      await clearSession();
      return const Result.failure(
        AuthFailure('Không có phiên đăng nhập cần khôi phục.'),
      );
    }

    if (storedSession == null || storedSession.isEmpty) {
      return const Result.failure(AuthFailure('Không có phiên đăng nhập.'));
    }

    final cached = _readCachedSession(storedSession);
    if (cached.isFailure) {
      await clearSession();
      return Result.failure(cached.error);
    }

    final meResponse = await _sendJsonRequest(
      'GET',
      '$_authBase/me',
      accessToken: cached.data.accessToken,
    );

    if (meResponse.isSuccess) {
      final refreshedSession = _mergeProfileIntoSession(
        meResponse.data,
        cached.data,
      );
      if (refreshedSession.isFailure) {
        await clearSession();
        return Result.failure(refreshedSession.error);
      }

      await _saveSession(refreshedSession.data);
      return Result.success(refreshedSession.data);
    }

    if (meResponse.error is! AuthFailure) {
      return Result.failure(meResponse.error);
    }

    final refreshToken = cached.data.refreshToken;
    if (refreshToken.isEmpty) {
      await clearSession();
      return const Result.failure(AuthFailure('Phiên đăng nhập đã hết hạn.'));
    }

    final refreshResponse = await _sendJsonRequest(
      'POST',
      '$_authBase/refresh',
      body: {'refreshToken': refreshToken},
    );

    if (refreshResponse.isFailure) {
      await clearSession();
      return Result.failure(refreshResponse.error);
    }

    final refreshedSession = _parseAuthSession(
      refreshResponse.data,
      rememberMe: rememberMe,
    );
    if (refreshedSession.isFailure) {
      await clearSession();
      return Result.failure(refreshedSession.error);
    }

    await _saveSession(refreshedSession.data);
    return Result.success(refreshedSession.data);
  }

  Future<Result<void, Failure>> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);

    if (refreshToken == null || refreshToken.isEmpty) {
      await clearSession();
      return const Result.success(null);
    }

    final response = await _sendJsonRequest(
      'POST',
      '$_authBase/logout',
      body: {'refreshToken': refreshToken},
    );

    await clearSession();

    if (response.isFailure && response.error is! AuthFailure) {
      return Result.failure(response.error);
    }

    return const Result.success(null);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_sessionKey);
    await prefs.remove(_rememberMeKey);
  }

  Future<Result<Map<String, dynamic>, Failure>> _sendJsonRequest(
    String method,
    String url, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) async {
    try {
      final uri = Uri.parse(url);
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (accessToken != null && accessToken.isNotEmpty)
          'Authorization': 'Bearer $accessToken',
      };

      late final http.Response response;
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          );
          break;
        default:
          return Result.failure(
            GenericFailure('Phương thức HTTP không được hỗ trợ: $method'),
          );
      }

      final decoded = _decodeResponse(response.body);
      if (decoded.isFailure) {
        return Result.failure(decoded.error);
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Result.success(decoded.data);
      }

      final message = _extractMessage(
        decoded.data,
        fallback: 'Đã xảy ra lỗi từ máy chủ.',
      );
      if (response.statusCode == 401 || response.statusCode == 403) {
        return Result.failure(AuthFailure(message));
      }

      return Result.failure(ServerFailure(message));
    } on SocketException {
      return const Result.failure(
        NetworkFailure('Không thể kết nối tới máy chủ. Hãy kiểm tra backend.'),
      );
    } on FormatException catch (error) {
      return Result.failure(
        ParseFailure('Dữ liệu phản hồi không hợp lệ: $error'),
      );
    } catch (error) {
      return Result.failure(
        GenericFailure('Có lỗi xảy ra khi xử lý đăng nhập: $error'),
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
        ParseFailure('Phản hồi không đúng định dạng JSON object.'),
      );
    } catch (error) {
      return Result.failure(ParseFailure('Không thể đọc dữ liệu JSON: $error'));
    }
  }

  Result<AuthSession, Failure> _parseAuthSession(
    Map<String, dynamic> payload, {
    required bool rememberMe,
  }) {
    final data = payload['data'];
    if (data is! Map<String, dynamic>) {
      return const Result.failure(
        ParseFailure('Thiếu dữ liệu đăng nhập từ backend.'),
      );
    }

    final tokens = data['tokens'];
    final profile = data['profile'];
    if (tokens is! Map<String, dynamic> || profile is! Map<String, dynamic>) {
      return const Result.failure(
        ParseFailure('Cấu trúc token hoặc profile không hợp lệ.'),
      );
    }

    return _sessionFromProfile(
      profile,
      accessToken: (tokens['accessToken'] ?? '').toString(),
      refreshToken: (tokens['refreshToken'] ?? '').toString(),
      rememberMe: rememberMe,
    );
  }

  Result<AuthSession, Failure> _mergeProfileIntoSession(
    Map<String, dynamic> payload,
    AuthSession cached,
  ) {
    final data = payload['data'];
    if (data is! Map<String, dynamic>) {
      return const Result.failure(
        ParseFailure('Thiếu profile hiện tại từ backend.'),
      );
    }

    return _sessionFromProfile(
      data,
      accessToken: cached.accessToken,
      refreshToken: cached.refreshToken,
      rememberMe: cached.rememberMe,
    );
  }

  Result<AuthSession, Failure> _sessionFromProfile(
    Map<String, dynamic> profile, {
    required String accessToken,
    required String refreshToken,
    required bool rememberMe,
  }) {
    final roles = ((profile['roles'] as List<dynamic>? ?? const []))
        .map((role) => role.toString().toUpperCase())
        .toList();
    final activeRole = (profile['activeRole'] ?? '').toString().toUpperCase();

    if (roles.isEmpty || activeRole.isEmpty) {
      return const Result.failure(
        AuthFailure('Tài khoản không có role hợp lệ.'),
      );
    }

    final studentProfile = profile['studentProfile'];
    final parentProfile = profile['parentProfile'];

    return Result.success(
      AuthSession(
        userId: (profile['userId'] ?? '').toString(),
        username: (profile['username'] ?? '').toString(),
        fullName: (profile['fullName'] ?? '').toString(),
        email: (profile['email'] ?? '').toString(),
        phone: (profile['phone'] ?? '').toString(),
        activeRole: activeRole,
        roles: roles,
        accessToken: accessToken,
        refreshToken: refreshToken,
        rememberMe: rememberMe,
        studentId: studentProfile is Map<String, dynamic>
            ? studentProfile['studentId']?.toString()
            : null,
        studentCode: studentProfile is Map<String, dynamic>
            ? studentProfile['studentCode']?.toString()
            : null,
        parentId: parentProfile is Map<String, dynamic>
            ? parentProfile['parentId']?.toString()
            : null,
      ),
    );
  }

  Result<AuthSession, Failure> _readCachedSession(String rawSession) {
    try {
      final decoded = jsonDecode(rawSession);
      if (decoded is! Map<String, dynamic>) {
        return const Result.failure(
          ParseFailure('Phiên đăng nhập lưu cục bộ không hợp lệ.'),
        );
      }

      return Result.success(AuthSession.fromJson(decoded));
    } catch (error) {
      return Result.failure(
        ParseFailure('Không thể đọc phiên đăng nhập đã lưu: $error'),
      );
    }
  }

  Future<void> _saveSession(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, session.accessToken);
    await prefs.setString(_refreshTokenKey, session.refreshToken);
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    await prefs.setBool(_rememberMeKey, session.rememberMe);
  }

  String _extractMessage(
    Map<String, dynamic> payload, {
    required String fallback,
  }) {
    final directMessage = payload['message'];
    if (directMessage is String && directMessage.trim().isNotEmpty) {
      return directMessage.trim();
    }

    final errors = payload['errors'];
    if (errors is List && errors.isNotEmpty) {
      return errors.first.toString();
    }

    return fallback;
  }
}
