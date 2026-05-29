import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/network/api_exception.dart';
import '../providers/user_provider.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';
import '../utils/toast_util.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;
  bool _obscurePassword = true;
  String? _emailErrorText;
  String? _passwordErrorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _normalizeEmail(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll('＠', '@')
        .replaceAll('．', '.')
        .replaceAll('。', '.')
        .replaceAll('﹒', '.')
        .replaceAll('｡', '.');
  }

  bool _isEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  void _syncEmailField(String email) {
    if (_emailController.text == email) {
      return;
    }
    _emailController.value = TextEditingValue(
      text: email,
      selection: TextSelection.collapsed(offset: email.length),
    );
  }

  void _clearFieldErrors() {
    if (_emailErrorText == null && _passwordErrorText == null) {
      return;
    }
    setState(() {
      _emailErrorText = null;
      _passwordErrorText = null;
    });
  }

  String _passwordMessage(String message) {
    return '密码错误';
  }

  Future<void> _login() async {
    final email = _normalizeEmail(_emailController.text);
    _syncEmailField(email);
    final password = _passwordController.text;
    setState(() {
      _emailErrorText = null;
      _passwordErrorText = null;
    });
    if (email.isEmpty) {
      setState(() => _emailErrorText = '请输入邮箱地址');
      return;
    }
    if (password.isEmpty) {
      setState(() => _passwordErrorText = '请输入密码');
      return;
    }
    if (password.length < 6 || password.length > 64) {
      setState(() => _passwordErrorText = '密码错误');
      return;
    }
    if (!_isEmail(email)) {
      setState(() => _emailErrorText = '请输入正确的邮箱地址');
      return;
    }
    setState(() => _submitting = true);
    try {
      await context.read<UserProvider>().loginByEmailPassword(
        email: email,
        password: password,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      final message = error.message.trim();
      setState(() {
        if (message.contains('邮箱')) {
          _emailErrorText = message;
        } else if (message.contains('密码') || error.code == 401) {
          _passwordErrorText = _passwordMessage(message);
        } else {
          _passwordErrorText = message.isEmpty ? '登录失败，请重试' : message;
        }
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _preview() async {
    final email = _normalizeEmail(_emailController.text);
    await context.read<UserProvider>().previewLogin(
      account: email.isEmpty ? 'admin@flashdrama.com' : email,
    );
    ToastUtil.show('已进入模拟管理员模式');
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF5A0711),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF3D0610),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF3D0610),
        body: _AuthScaffold(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _LogoMark(),
              const SizedBox(height: 18),
              const Text(
                'FlashDrama',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '短剧热爱者的闪燃入口',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFFCFB9),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 30),
              _AuthPanel(
                title: '邮箱登录',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _RedField(
                      controller: _emailController,
                      icon: Icons.mail_outline,
                      label: '邮箱',
                      hintText: '请输入邮箱地址',
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailErrorText,
                      onChanged: (_) => _clearFieldErrors(),
                    ),
                    const SizedBox(height: 14),
                    _RedField(
                      controller: _passwordController,
                      icon: Icons.lock_outline,
                      label: '密码',
                      hintText: '请输入密码',
                      obscureText: _obscurePassword,
                      errorText: _passwordErrorText,
                      onChanged: (_) => _clearFieldErrors(),
                      suffix: IconButton(
                        tooltip: _obscurePassword ? '显示密码' : '隐藏密码',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _PrimaryButton(
                      label: _submitting ? '登录中...' : '登录',
                      onPressed: _submitting ? null : _login,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () async {
                            final registeredEmail = await Navigator.of(
                              context,
                            ).push<String>(
                              MaterialPageRoute(
                                builder: (_) => const RegisterPage(),
                              ),
                            );
                            if (registeredEmail != null &&
                                registeredEmail.isNotEmpty) {
                              _emailController.text = registeredEmail;
                              _passwordController.clear();
                            }
                          },
                          style: _smallLinkStyle(),
                          child: const Text('新用户注册'),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () async {
                            final resetEmail = await Navigator.of(
                              context,
                            ).push<String>(
                              MaterialPageRoute(
                                builder: (_) => ForgotPasswordPage(
                                  initialEmail: _emailController.text,
                                ),
                              ),
                            );
                            if (resetEmail != null && resetEmail.isNotEmpty) {
                              _emailController.text = resetEmail;
                              _passwordController.clear();
                              if (mounted) {
                                ToastUtil.show('密码已重置，请重新登录');
                              }
                            }
                          },
                          style: _smallLinkStyle(),
                          child: const Text('忘记密码'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: _preview,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFF4C36A),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
                child: const Text('模拟管理员登录'),
              ),
              const SizedBox(height: 12),
              const Text(
                '登录即代表同意用户服务协议与隐私条款，并开启闪燃会员权益映射服务。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFE6A8A3),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _smallLinkStyle() {
    return TextButton.styleFrom(
      foregroundColor: const Color(0xFFF4C36A),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      minimumSize: const Size(0, 28),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
    );
  }
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7C101E),
            Color(0xFF5A0711),
            Color(0xFF4A0712),
            Color(0xFF3D0610),
          ],
          stops: [0, 0.36, 0.7, 1],
        ),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final topInset = MediaQuery.paddingOf(context).top;
            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, topInset + 30, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 420,
                    minHeight: constraints.maxHeight - topInset - 54,
                  ),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
class _AuthPanel extends StatelessWidget {
  const _AuthPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF6A1120).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8F1422).withValues(alpha: 0.34),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFE6D1),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _RedField extends StatelessWidget {
  const _RedField({
    required this.controller,
    required this.icon,
    required this.label,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.errorText,
    this.onChanged,
    this.suffix,
  });

  final TextEditingController controller;
  final IconData icon;
  final String label;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      style: const TextStyle(
        color: Color(0xFFFFF3EA),
        fontWeight: FontWeight.w800,
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        prefixIconColor: const Color(0xFFF4C36A),
        labelText: label,
        labelStyle: const TextStyle(
          color: Color(0xFFF4C36A),
          fontWeight: FontWeight.w900,
        ),
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFFE0A59B),
          fontWeight: FontWeight.w600,
        ),
        suffixIcon: suffix,
        suffixIconColor: const Color(0xFFF4C36A),
        errorText: errorText,
        errorMaxLines: 2,
        errorStyle: const TextStyle(
          color: Color(0xFFFFB1B8),
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
        filled: true,
        fillColor: const Color(0xFF7A1828),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFB72A39), width: 1.4),
          borderRadius: BorderRadius.circular(18),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFB72A39), width: 1.4),
          borderRadius: BorderRadius.circular(18),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFF4C36A), width: 1.8),
          borderRadius: BorderRadius.circular(18),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFFF5C68), width: 1.8),
          borderRadius: BorderRadius.circular(18),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFFF5C68), width: 2),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFC92336), Color(0xFFFF4F45), Color(0xFFF4C36A)],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC92336).withValues(alpha: 0.38),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC92336).withValues(alpha: 0.42),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Image.asset(
            'assets/images/brand/login_logo.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
