import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/auth_api.dart';
import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../providers/user_provider.dart';
import '../utils/toast_util.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _accountController = TextEditingController();
  final _codeController = TextEditingController();
  Timer? _timer;
  int _countdown = 0;
  bool _usePhone = true;
  bool _submitting = false;

  @override
  void dispose() {
    _timer?.cancel();
    _accountController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _switchMode(bool phone) {
    setState(() {
      _usePhone = phone;
      _accountController.clear();
      _codeController.clear();
    });
  }

  Future<void> _sendCode() async {
    final account = _accountController.text.trim();
    if (account.isEmpty) {
      ToastUtil.show(_usePhone ? '请输入手机号' : '请输入邮箱地址');
      return;
    }
    if (_usePhone && !RegExp(r'^1\d{10}$').hasMatch(account)) {
      ToastUtil.show('请输入正确的手机号');
      return;
    }
    if (!_usePhone &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(account)) {
      ToastUtil.show('请输入正确的邮箱地址');
      return;
    }
    if (_usePhone) {
      await AuthApi.sendSms(mobile: account);
    } else {
      ToastUtil.show('邮箱验证码已模拟发送');
    }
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
  }

  Future<void> _login() async {
    final account = _accountController.text.trim();
    final code = _codeController.text.trim();
    if (account.isEmpty || code.isEmpty) {
      ToastUtil.show('请输入账号和验证码');
      return;
    }
    setState(() => _submitting = true);
    try {
      if (_usePhone) {
        await context.read<UserProvider>().loginBySms(
          mobile: account,
          code: code,
        );
      } else {
        await context.read<UserProvider>().previewLogin(account: account);
        ToastUtil.show('登录成功');
      }
      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _preview() async {
    await context.read<UserProvider>().previewLogin(
      account: _accountController.text.trim().isEmpty
          ? '138****9527'
          : _accountController.text.trim(),
    );
    ToastUtil.show('已进入闪燃体验模式');
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4A0404), Color(0xFF1C0101), Color(0xFF0A0000)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Stack(
            children: [
              const _FilmStrip(top: 28, left: -90, angle: -0.42),
              const _FilmStrip(bottom: 40, right: -110, angle: -0.42),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _LogoMark(),
                        const SizedBox(height: 22),
                        ShaderMask(
                          shaderCallback: (rect) => const LinearGradient(
                            colors: [
                              Colors.white,
                              AppTheme.brandGold,
                              Colors.white,
                            ],
                          ).createShader(rect),
                          child: const Text(
                            'FlashDrama',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _LoginSegment(
                          usePhone: _usePhone,
                          onChanged: _switchMode,
                        ),
                        const SizedBox(height: 18),
                        _GoldField(
                          controller: _accountController,
                          icon: _usePhone
                              ? Icons.phone_android
                              : Icons.mail_outline,
                          label: _usePhone ? '手机号' : '邮箱',
                          hintText: _usePhone ? '请输入手机号' : '请输入邮箱地址',
                          keyboardType: _usePhone
                              ? TextInputType.phone
                              : TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        _GoldField(
                          controller: _codeController,
                          icon: Icons.verified_user_outlined,
                          label: '验证码',
                          hintText: '请输入验证码',
                          keyboardType: TextInputType.number,
                          suffix: TextButton(
                            onPressed: _countdown > 0 ? null : _sendCode,
                            child: Text(
                              _countdown > 0 ? '${_countdown}s' : '获取验证码',
                              style: const TextStyle(
                                color: AppTheme.brandGold,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppTheme.brandRed,
                                  Color(0xFFFF8C00),
                                  AppTheme.brandGold,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.brandRed.withValues(
                                    alpha: 0.34,
                                  ),
                                  blurRadius: 22,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              onPressed: _submitting ? null : _login,
                              child: Text(_submitting ? '登录中...' : '登录'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _preview,
                          child: const Text(
                            '本地体验闪燃原型',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          '登录即代表同意用户服务协议与隐私条款，并开启闪燃会员权益映射服务。',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textDim,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                      ],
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

class _LoginSegment extends StatelessWidget {
  const _LoginSegment({required this.usePhone, required this.onChanged});

  final bool usePhone;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFF180303).withValues(alpha: 0.9),
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          _SegmentButton(
            label: '手机号登录',
            selected: usePhone,
            onTap: () => onChanged(true),
          ),
          _SegmentButton(
            label: '邮箱登录',
            selected: !usePhone,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFFFF9F1C), AppTheme.brandRed],
                  )
                : null,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.textSecondary,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldField extends StatelessWidget {
  const _GoldField({
    required this.controller,
    required this.icon,
    required this.label,
    required this.hintText,
    this.keyboardType,
    this.suffix,
  });

  final TextEditingController controller;
  final IconData icon;
  final String label;
  final String hintText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        labelStyle: const TextStyle(
          color: AppTheme.brandGold,
          fontWeight: FontWeight.w800,
        ),
        hintText: hintText,
        suffixIcon: suffix == null
            ? null
            : Padding(padding: const EdgeInsets.only(right: 8), child: suffix),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 98,
      height: 98,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.brandRed, Color(0xFF450505)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.brandRed.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brandRed.withValues(alpha: 0.48),
            blurRadius: 28,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1C0101),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.brandGold, width: 3),
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppTheme.brandGold, AppTheme.brandRed],
                ),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const Positioned(
              top: 17,
              child: Icon(
                Icons.local_fire_department,
                color: AppTheme.brandGold,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilmStrip extends StatelessWidget {
  const _FilmStrip({
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.angle,
  });

  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: angle,
        child: Opacity(
          opacity: 0.16,
          child: Container(
            width: MediaQuery.of(context).size.width * 1.5,
            height: 58,
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: Colors.white, width: 3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                10,
                (_) => Container(
                  width: 42,
                  height: 28,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24),
                    borderRadius: BorderRadius.circular(4),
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
