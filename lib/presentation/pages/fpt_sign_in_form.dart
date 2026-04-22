import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/auth_controller.dart';
import 'package:myfschools/presentation/pages/forgot_password_screen.dart';
import 'package:myfschools/presentation/pages/mobile_session_router.dart';
import 'package:myfschools/presentation/widgets/app_button.dart';

class FptSignInForm extends StatefulWidget {
  const FptSignInForm({super.key});

  @override
  State<FptSignInForm> createState() => _FptSignInFormState();
}

class _FptSignInFormState extends State<FptSignInForm> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthController _authController = AuthController();

  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showSnackBar(
        'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.',
        AppColors.warning,
      );
      return;
    }

    setState(() => _isLoading = true);
    final result = await _authController.login(
      username,
      password,
      rememberMe: _rememberMe,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);

    if (result.isFailure) {
      _showSnackBar(result.error.message, AppColors.danger);
      return;
    }

    final session = result.data;
    if (!supportsMobileRole(session)) {
      await _authController.clearSession();
      if (!mounted) {
        return;
      }
      _showSnackBar(
        'Tài khoản này không có quyền đăng nhập trên mobile.',
        AppColors.danger,
      );
      return;
    }

    if (session.hasMultipleMobileRoles) {
      _showRolePickerDialog(session);
      return;
    }

    if (!hasActiveMobileRole(session)) {
      await _selectSingleMobileRole(session.mobileRoles.first);
      return;
    }

    _openSession(session);
  }

  void _showRolePickerDialog(AuthSession session) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.blue.withValues(alpha: 0.12),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 40,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Xin chào, ${session.fullName}!',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Chọn vai trò bạn muốn dùng trên mobile.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (session.isParent)
                  _roleButton(
                    icon: Icons.family_restroom,
                    title: 'Phụ huynh',
                    subtitle: 'Theo dõi việc học và thông báo của con',
                    color: AppColors.success,
                    onTap: () => _selectRole(dialogContext, 'PARENT'),
                  ),
                if (session.isParent && session.isStudent)
                  const SizedBox(height: 12),
                if (session.isStudent)
                  _roleButton(
                    icon: Icons.school_rounded,
                    title: 'Học sinh',
                    subtitle: 'Xem lịch học, điểm số và đơn từ',
                    color: AppColors.blue,
                    onTap: () => _selectRole(dialogContext, 'STUDENT'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectRole(BuildContext dialogContext, String roleCode) async {
    Navigator.of(dialogContext).pop();
    await _selectSingleMobileRole(roleCode);
  }

  Future<void> _selectSingleMobileRole(String roleCode) async {
    setState(() => _isLoading = true);
    final result = await _authController.selectRole(roleCode);
    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);

    if (result.isFailure) {
      _showSnackBar(result.error.message, AppColors.danger);
      return;
    }

    _openSession(result.data);
  }

  void _openSession(AuthSession session) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => buildMobileHome(session)),
    );
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  Widget _roleButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(16),
      color: color.withValues(alpha: 0.06),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: color.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 32),
          Image.asset(
            'assets/images/Logo_FPT_Education.png',
            width: 180,
            height: 180,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Đăng nhập',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Mobile hiện hỗ trợ vai trò Học sinh và Phụ huynh.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          _label('Tên đăng nhập'),
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(
              hintText: 'Nhập username đã được cấp',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: AppColors.blue,
              ),
              border: UnderlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          _label('Mật khẩu'),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              hintText: 'Nhập mật khẩu',
              border: const UnderlineInputBorder(),
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.blue,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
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
                        setState(() => _rememberMe = value ?? true);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Ghi nhớ phiên'),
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
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            const CircularProgressIndicator(color: AppColors.blue)
          else
            AppButton(title: 'Đăng nhập', onPressed: _handleLogin),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.warning),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tài khoản Admin vui lòng đăng nhập trên web portal.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          const Text(
            'Copyright Version 2.0.0',
            style: TextStyle(color: Colors.grey, fontSize: 12),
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
          color: AppColors.blue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
