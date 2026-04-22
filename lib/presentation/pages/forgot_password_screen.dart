import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/presentation/widgets/app_button.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Khôi phục tài khoản'),
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lock_reset_rounded, color: AppColors.warning),
                      SizedBox(width: 10),
                      Text(
                        'Chưa hỗ trợ trên mobile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Luồng quên mật khẩu đang được chuyển sang web/admin portal để đảm bảo xác minh tài khoản đúng vai trò.',
                    style: TextStyle(height: 1.5),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Tạm thời, hãy liên hệ nhà trường hoặc quản trị viên để được cấp lại mật khẩu.',
                    style: TextStyle(height: 1.5),
                  ),
                ],
              ),
            ),
            const Spacer(),
            AppButton(
              title: 'Quay lại đăng nhập',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
