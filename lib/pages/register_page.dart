import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/auth_api.dart';
import '../core/app_routes.dart';
import '../l10n/app_text.dart';
import '../providers/user_provider.dart';
import '../utils/toast_util.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Timer? _timer;
  int _countdown = 0;
  bool _saving = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _codeErrorText;

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  Future<void> _sendCode() async {
    final email = _normalizeEmail(_emailController.text);
    _syncEmailField(email);
    if (email.isEmpty) {
      ToastUtil.show(AppText.cached('emailRequired'));
      return;
    }
    if (!_isEmail(email)) {
      ToastUtil.show(AppText.cached('emailInvalid'));
      return;
    }
    await AuthApi.sendEmailRegisterCode(email: email);
    ToastUtil.show(AppText.cached('codeSent'));
    _timer?.cancel();
    setState(() => _countdown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown <= 1) {
        timer.cancel();
        setState(() => _countdown = 0);
        return;
      }
      setState(() => _countdown--);
    });
  }

  Future<void> _save() async {
    final email = _normalizeEmail(_emailController.text);
    _syncEmailField(email);
    final code = _codeController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty) {
      ToastUtil.show(AppText.cached('emailRequired'));
      return;
    }
    if (!_isEmail(email)) {
      ToastUtil.show(AppText.cached('emailInvalid'));
      return;
    }
    if (code.isEmpty) {
      setState(() => _codeErrorText = context.t('codeRequiredFirst'));
      return;
    }
    if (password.isEmpty || confirmPassword.isEmpty) {
      ToastUtil.show(AppText.cached('passwordConfirmRequired'));
      return;
    }
    if (password.length < 6) {
      ToastUtil.show(AppText.cached('passwordMin6'));
      return;
    }
    if (password != confirmPassword) {
      ToastUtil.show(AppText.cached('passwordMismatch'));
      return;
    }

    setState(() => _saving = true);
    try {
      await context.read<UserProvider>().register(
        email: email,
        code: code,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF4A0712),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF260108),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF260108),
        appBar: AppBar(
          title: Text(context.t('emailRegister')),
          backgroundColor: const Color(0xFF4A0712),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF5A0711),
                Color(0xFF7C101E),
                Color(0xFF3D0610),
                Color(0xFF260108),
              ],
              stops: [0, 0.34, 0.72, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                top: -70,
                right: -80,
                child: _RegisterOrbit(size: 250),
              ),
              const Positioned(
                top: 120,
                left: -120,
                child: _RegisterOrbit(size: 300),
              ),
              const Positioned(
                bottom: -120,
                right: -130,
                child: _RegisterOrbit(size: 310),
              ),
              SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(34, 48, 34, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            context.t('createEmailAccount'),
                            style: const TextStyle(
                              color: Color(0xFFFFE6D1),
                              fontSize: 34,
                              height: 1.35,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 52),
                          _RegisterField(
                            controller: _emailController,
                            icon: Icons.mail_outline,
                            hintText: context.t('emailRequired'),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 20),
                          _RegisterField(
                            controller: _codeController,
                            icon: Icons.verified_user_outlined,
                            hintText: context.t('enterCode'),
                            keyboardType: TextInputType.number,
                            errorText: _codeErrorText,
                            onChanged: (_) {
                              if (_codeErrorText != null &&
                                  _codeController.text.trim().isNotEmpty) {
                                setState(() => _codeErrorText = null);
                              }
                            },
                            suffix: TextButton(
                              onPressed: _countdown > 0 ? null : _sendCode,
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFF4C36A),
                                disabledForegroundColor: const Color(
                                  0xFFB88760,
                                ),
                                padding: const EdgeInsets.only(right: 14),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                              child: Text(
                                _countdown > 0 ? '${_countdown}s' : context.t('getCode'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _RegisterField(
                            controller: _passwordController,
                            icon: Icons.lock_outline,
                            hintText: context.t('enterPassword6'),
                            obscureText: _obscurePassword,
                            suffix: IconButton(
                              tooltip: _obscurePassword
                                  ? context.t('showPassword')
                                  : context.t('hidePassword'),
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
                          const SizedBox(height: 20),
                          _RegisterField(
                            controller: _confirmPasswordController,
                            icon: Icons.lock_reset_outlined,
                            hintText: context.t('enterConfirmPassword'),
                            obscureText: _obscureConfirmPassword,
                            suffix: IconButton(
                              tooltip: _obscureConfirmPassword
                                  ? context.t('showPassword')
                                  : context.t('hidePassword'),
                              onPressed: () => setState(
                                () => _obscureConfirmPassword =
                                    !_obscureConfirmPassword,
                              ),
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: 34),
                          Center(
                            child: SizedBox(
                              width: 220,
                              height: 54,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF8D1B2B),
                                      Color(0xFFC92336),
                                      Color(0xFFF4C36A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFF4C36A,
                                      ).withValues(alpha: 0.24),
                                      blurRadius: 22,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                  ),
                                  onPressed: _saving ? null : _save,
                                  child: Text(
                                    _saving
                                        ? context.t('registering')
                                        : context.t('register'),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterOrbit extends StatelessWidget {
  const _RegisterOrbit({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFFFE6D1).withValues(alpha: 0.12),
          ),
        ),
      ),
    );
  }
}

class _RegisterField extends StatelessWidget {
  const _RegisterField({
    required this.controller,
    required this.icon,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.errorText,
    this.onChanged,
    this.suffix,
  });

  final TextEditingController controller;
  final IconData icon;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF120005).withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFFFFE6D1).withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: TextField(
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
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFFE0A59B),
            fontWeight: FontWeight.w700,
          ),
          errorText: errorText,
          errorStyle: const TextStyle(
            color: Color(0xFFFF9AA1),
            fontWeight: FontWeight.w800,
          ),
          suffixIcon: suffix,
          prefixIconColor: const Color(0xFFF4C36A),
          suffixIconColor: const Color(0xFFF4C36A),
          filled: true,
          fillColor: const Color(0xFF4B2024).withValues(alpha: 0.94),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFF4C36A), width: 1.1),
            borderRadius: BorderRadius.circular(28),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFF4C36A), width: 1.1),
            borderRadius: BorderRadius.circular(28),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFFFD88A), width: 1.8),
            borderRadius: BorderRadius.circular(28),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFFF5C68), width: 1.8),
            borderRadius: BorderRadius.circular(28),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFFF5C68), width: 2),
            borderRadius: BorderRadius.circular(28),
          ),
        ),
      ),
    );
  }
}
