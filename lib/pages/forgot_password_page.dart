import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/auth_api.dart';
import '../core/network/api_exception.dart';
import '../l10n/app_text.dart';
import '../utils/toast_util.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Timer? _timer;
  int _countdown = 0;
  bool _saving = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _emailController.text = _normalizeEmail(widget.initialEmail);
  }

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
    try {
      await AuthApi.sendEmailPasswordResetCode(email: email, showError: false);
      ToastUtil.show(AppText.cached('codeSent'));
      _timer?.cancel();
      setState(() => _countdown = 60);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_countdown <= 1) {
          timer.cancel();
          setState(() => _countdown = 0);
        } else {
          setState(() => _countdown--);
        }
      });
    } on ApiException catch (error) {
      ToastUtil.show(_passwordResetCodeErrorText(error));
    }
  }

  String _passwordResetCodeErrorText(ApiException error) {
    if (error.code == 404 || error.code == 405) {
      return AppText.cached('resetCodeBackendMissing');
    }
    final message = error.message.trim();
    if (message.isEmpty) {
      return AppText.cached('resetCodeSendFailed');
    }
    if (message.contains('发送失败')) {
      return '$message${AppText.cached('resetCodeConfigSuffix')}';
    }
    return message;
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
      ToastUtil.show(AppText.cached('enterCode'));
      return;
    }
    if (password.isEmpty || confirmPassword.isEmpty) {
      ToastUtil.show(AppText.cached('enterNewPasswordConfirm'));
      return;
    }
    if (password.length < 8) {
      ToastUtil.show(AppText.cached('passwordMin8'));
      return;
    }
    if (password != confirmPassword) {
      ToastUtil.show(AppText.cached('passwordMismatch'));
      return;
    }

    setState(() => _saving = true);
    try {
      await AuthApi.resetEmailPassword(
        email: email,
        code: code,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(email);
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
          title: Text(context.t('forgotPassword')),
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
          child: SafeArea(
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
                        context.t('resetLoginPassword'),
                        style: const TextStyle(
                          color: Color(0xFFFFE6D1),
                          fontSize: 34,
                          height: 1.35,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 52),
                      _ResetField(
                        controller: _emailController,
                        icon: Icons.mail_outline,
                        hintText: context.t('emailRequired'),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 20),
                      _ResetField(
                        controller: _codeController,
                        icon: Icons.verified_user_outlined,
                        hintText: context.t('enterCode'),
                        keyboardType: TextInputType.number,
                        suffix: TextButton(
                          onPressed: _countdown > 0 ? null : _sendCode,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFF4C36A),
                            disabledForegroundColor: const Color(0xFFB88760),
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
                      _ResetField(
                        controller: _passwordController,
                        icon: Icons.lock_outline,
                        hintText: context.t('newPasswordHint8'),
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
                      _ResetField(
                        controller: _confirmPasswordController,
                        icon: Icons.lock_reset_outlined,
                        hintText: context.t('enterConfirmNewPassword'),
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
                                    ? context.t('saving')
                                    : context.t('save'),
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
        ),
      ),
    );
  }
}

class _ResetField extends StatelessWidget {
  const _ResetField({
    required this.controller,
    required this.icon,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
  });

  final TextEditingController controller;
  final IconData icon;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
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
        ),
      ),
    );
  }
}
