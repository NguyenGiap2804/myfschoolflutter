import 'package:flutter_test/flutter_test.dart';
import 'package:myfschools/data/datasources/auth_controller.dart';
import 'package:myfschools/presentation/pages/mobile_session_router.dart';

void main() {
  group('mobile session routing', () {
    const studentSession = AuthSession(
      userId: '1',
      username: 'student01',
      fullName: 'Student One',
      email: 'student01@example.com',
      phone: '0123456789',
      activeRole: 'STUDENT',
      roles: ['STUDENT'],
      accessToken: 'access',
      refreshToken: 'refresh',
      rememberMe: true,
      studentId: '1001',
      studentCode: 'SE1001',
    );

    const parentSession = AuthSession(
      userId: '2',
      username: 'parent01',
      fullName: 'Parent One',
      email: 'parent01@example.com',
      phone: '0987654321',
      activeRole: 'PARENT',
      roles: ['PARENT'],
      accessToken: 'access',
      refreshToken: 'refresh',
      rememberMe: true,
      parentId: '501',
    );

    const adminSession = AuthSession(
      userId: '3',
      username: 'admin01',
      fullName: 'Admin One',
      email: 'admin01@example.com',
      phone: '0111111111',
      activeRole: 'ADMIN',
      roles: ['ADMIN'],
      accessToken: 'access',
      refreshToken: 'refresh',
      rememberMe: true,
    );

    test('supports student and parent roles on mobile', () {
      expect(supportsMobileRole(studentSession), isTrue);
      expect(supportsMobileRole(parentSession), isTrue);
      expect(supportsMobileRole(adminSession), isFalse);
    });

    test('detects whether the active mobile role is usable', () {
      expect(hasActiveMobileRole(studentSession), isTrue);
      expect(hasActiveMobileRole(parentSession), isTrue);
      expect(hasActiveMobileRole(adminSession), isFalse);
    });
  });
}
