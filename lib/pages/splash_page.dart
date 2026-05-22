import 'dart:async';
import 'dart:math' as math;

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
      backgroundColor: AppTheme.darkBg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goHome,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.18),
              radius: 1.05,
              colors: [
                Color(0xFF641008),
                Color(0xFF2A0303),
                Color(0xFF080000),
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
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
                      return _BrandLogo(progress: _controller.value);
                    },
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 28,
                  child: Column(
                    children: const [
                      Text(
                        'FlashDrama\u30fb\u6301\u6709\u5373\u80a1\u4e1c',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Version 1.0.0',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final glow = 0.45 + math.sin(progress * math.pi) * 0.28;
    final scale = 0.98 + math.sin(progress * math.pi) * 0.04;
    return Transform.scale(
      scale: scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 172,
            height: 172,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.brandRed.withValues(alpha: glow),
                  blurRadius: 44,
                  spreadRadius: 8,
                ),
                BoxShadow(
                  color: AppTheme.brandGold.withValues(alpha: glow * 0.55),
                  blurRadius: 78,
                  spreadRadius: 4,
                ),
              ],
            ),
          ),
          CustomPaint(
            size: const Size(164, 164),
            painter: _FlameGlowPainter(progress),
          ),
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              gradient: AppTheme.flameGradient,
              borderRadius: BorderRadius.circular(34),
              border: Border.all(
                color: AppTheme.brandGold.withValues(alpha: 0.62),
                width: 1.4,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned(
                  top: 18,
                  child: Icon(
                    Icons.local_fire_department,
                    color: AppTheme.brandGold,
                    size: 38,
                  ),
                ),
                Positioned(
                  bottom: 28,
                  child: Container(
                    width: 70,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF210202),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white70, width: 2),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                ),
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: 22,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      4,
                      (_) => Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppTheme.brandGold.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlameGlowPainter extends CustomPainter {
  _FlameGlowPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final center = size.center(Offset.zero);
    for (var i = 0; i < 12; i++) {
      final angle = (math.pi * 2 / 12) * i + progress * math.pi * 0.35;
      final radius = 66 + math.sin(progress * math.pi + i) * 6;
      final start = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final end = Offset(
        center.dx + math.cos(angle) * (radius + 14),
        center.dy + math.sin(angle) * (radius + 14),
      );
      paint.color = Color.lerp(
        AppTheme.brandRed,
        AppTheme.brandGold,
        (math.sin(progress * math.pi + i) + 1) / 2,
      )!
          .withValues(alpha: 0.72);
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FlameGlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
