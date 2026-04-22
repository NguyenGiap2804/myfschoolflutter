import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/auth_controller.dart';
import 'package:myfschools/presentation/pages/fpt_sign_in_screen.dart';
import 'package:myfschools/presentation/pages/mobile_session_router.dart';

class MobileAuthGate extends StatefulWidget {
  const MobileAuthGate({super.key});

  @override
  State<MobileAuthGate> createState() => _MobileAuthGateState();
}

class _MobileAuthGateState extends State<MobileAuthGate> {
  final AuthController _authController = AuthController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final result = await _authController.restoreSession();
    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      _replaceWith(const FptSignInScreen());
      return;
    }

    var session = result.data;
    if (!supportsMobileRole(session)) {
      await _authController.clearSession();
      if (!mounted) {
        return;
      }
      _replaceWith(const FptSignInScreen());
      return;
    }

    if (!hasActiveMobileRole(session)) {
      final roleResult = await _authController.selectRole(
        session.mobileRoles.first,
      );
      if (!mounted) {
        return;
      }
      if (roleResult.isFailure) {
        await _authController.clearSession();
        if (!mounted) {
          return;
        }
        _replaceWith(const FptSignInScreen());
        return;
      }
      session = roleResult.data;
    }

    _replaceWith(buildMobileHome(session));
  }

  void _replaceWith(Widget page) {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.blue),
            SizedBox(height: 16),
            Text(
              'Đang kiểm tra phiên đăng nhập...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
