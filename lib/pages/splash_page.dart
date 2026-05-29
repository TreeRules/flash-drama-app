import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _timer = Timer(const Duration(seconds: 2), _goHome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    if (_navigated || !mounted) {
      return;
    }
    _navigated = true;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF280406),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goHome,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF3A0506),
                Color(0xFF650D08),
                Color(0xFF4A0808),
                Color(0xFF2D0708),
                Color(0xFF350A0A),
              ],
              stops: [0, 0.26, 0.55, 0.82, 1],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(child: CustomPaint(painter: _SplashBackdropPainter())),
                ),
                Positioned(
                  top: 18,
                  right: 18,
                  child: TextButton(
                    onPressed: _goHome,
                    child: const Text(
                      '\u8df3\u8fc7',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return _SplashBrand(progress: _controller.value);
                    },
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 28,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.085),
                          AppTheme.brandGold.withValues(alpha: 0.045),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.brandGold.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      children: const [
                        Text(
                          'FlashDrama・持有即股东',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Version 1.0.0',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashBackdropPainter extends CustomPainter {
  const _SplashBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final haloPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.05),
        radius: 0.7,
        colors: [
          AppTheme.brandRed.withValues(alpha: 0.32),
          AppTheme.brandGold.withValues(alpha: 0.10),
          Colors.transparent,
        ],
        stops: const [0, 0.48, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, haloPaint);

    final lowerGlow = Path()
      ..moveTo(0, size.height * 0.72)
      ..cubicTo(
        size.width * 0.26,
        size.height * 0.62,
        size.width * 0.66,
        size.height * 0.70,
        size.width,
        size.height * 0.56,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      lowerGlow,
      Paint()..color = const Color(0xFF6F120A).withValues(alpha: 0.28),
    );

    final bottomSheen = Path()
      ..moveTo(0, size.height * 0.86)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.79,
        size.width * 0.62,
        size.height * 0.90,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      bottomSheen,
      Paint()..color = AppTheme.brandGold.withValues(alpha: 0.055),
    );
  }

  @override
  bool shouldRepaint(covariant _SplashBackdropPainter oldDelegate) => false;
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final pulse = Curves.easeInOut.transform(progress);
    final glow = 0.36 + pulse * 0.22;
    final scale = 0.98 + pulse * 0.035;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 168,
        height: 168,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppTheme.brandRed.withValues(alpha: glow),
              blurRadius: 44,
              spreadRadius: 4,
            ),
            BoxShadow(
              color: AppTheme.brandGold.withValues(alpha: glow * 0.48),
              blurRadius: 72,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Image.asset(
          'assets/images/brand/splash_logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _SplashBrand extends StatelessWidget {
  const _SplashBrand({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _BrandLogo(progress: progress),
        const SizedBox(height: 22),
        const Text(
          'FlashDrama',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '精选短剧，随时开播',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
