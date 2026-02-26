import 'package:flutter/material.dart';
import 'package:note_mission_app/screens/home_page.dart';
import 'package:note_mission_app/screens/home_wrapper_screen.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import 'forgot_password_screen.dart';

class FptSignInForm extends StatefulWidget {
  const FptSignInForm({super.key});

  @override
  State<FptSignInForm> createState() => _FptSignInFormState();
}

class _FptSignInFormState extends State<FptSignInForm> {
  bool _rememberMe = true;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 32),

          /// Logo (tạm dùng Icon, sau bạn thay Image.asset)
          /// Logo
          Center(
            child: Image.asset(
              'assets/images/Logo_FPT_Education.png',
              width: 180,
              height: 180,
              fit: BoxFit.contain,
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Đăng nhập',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 24),

          _label('Tên đăng nhập'),
          const TextField(
            decoration: InputDecoration(
              hintText: 'email or mã sinh viên',
              border: UnderlineInputBorder(),
            ),
          ),

          const SizedBox(height: 24),

          _label('Mật khẩu'),
          TextField(
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              border: const UnderlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// Remember + Forgot password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Ghi nhớ'),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Quên mật khẩu',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          AppButton(
            title: 'Sign in',
            onPressed: () {
              Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => const HomeWrapperScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 48),

          const Text(
            'Copywrite Version 1.2.8',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 12,
              height: 50,
            ),
          ),


          const SizedBox(height: 60),

        ],


      ),

    );
  }


  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
