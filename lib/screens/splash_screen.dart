import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

// Full-screen splash: logo spring-in, name fade, loading bar, then onComplete.
class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _logoCtrl;
  late final AnimationController _nameCtrl;
  late final AnimationController _barCtrl;

  // Animations
  late final Animation<double> _logoScale;
  late final Animation<double> _nameOpacity;
  late final Animation<Offset> _nameSlide;
  late final Animation<double> _barProgress;

  // spring curve: cubic-bezier(0.34, 1.56, 0.64, 1)
  static const _springCurve = Cubic(0.34, 1.56, 0.64, 1.0);

  static const _navDelay = Duration(milliseconds: 2500);

  late final Timer _navTimer;

  @override
  void initState() {
    super.initState();

    // Logo: scale 0.78 → 1.0 with spring
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: _springCurve),
    );

    // App name: fade + slide up
    _nameCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _nameOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _nameCtrl, curve: Curves.easeOut),
    );
    // 8px vertical slide
    _nameSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _nameCtrl, curve: Curves.easeOut));

    // Loading bar: 0 → 100%
    _barCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _barProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _barCtrl, curve: Curves.easeInOut),
    );

    // Staggered start
    _logoCtrl.forward();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _nameCtrl.forward();
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _barCtrl.forward();
    });

    _navTimer = Timer(_navDelay, () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _navTimer.cancel();
    _logoCtrl.dispose();
    _nameCtrl.dispose();
    _barCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SizedBox.expand(
        child: Stack(
          children: [
              Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _logoScale,
                    child: const _LogoMark(),
                  ),
                  const SizedBox(height: 12),
                  FadeTransition(
                    opacity: _nameOpacity,
                    child: SlideTransition(
                      position: _nameSlide,
                      child: const Text(
                        'GradeUp',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom loading bar
            Positioned(
              bottom: 44,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 120,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: AnimatedBuilder(
                      animation: _barProgress,
                      builder: (context, _) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            // Track — white at 25% opacity
                            Container(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                            // Fill — white, grows left-to-right
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: _barProgress.value,
                                child: Container(color: Colors.white),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Logo mark: two stacked chevrons, outer solid white + inner 55% opacity.

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(52, 52),
      painter: _LogoPainter(),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Scale from the 48×48 viewBox to the actual widget size.
    canvas.scale(size.width / 48, size.height / 48);

    // Outer chevron (solid white): M24 12 L36 28 L32 28 L24 18 L16 28 L12 28 Z
    final outerPath = Path()
      ..moveTo(24, 12)
      ..lineTo(36, 28)
      ..lineTo(32, 28)
      ..lineTo(24, 18)
      ..lineTo(16, 28)
      ..lineTo(12, 28)
      ..close();

    canvas.drawPath(
      outerPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );

    // Inner chevron (55% white): M24 20 L32 32 L28 32 L24 26 L20 32 L16 32 Z
    final innerPath = Path()
      ..moveTo(24, 20)
      ..lineTo(32, 32)
      ..lineTo(28, 32)
      ..lineTo(24, 26)
      ..lineTo(20, 32)
      ..lineTo(16, 32)
      ..close();

    canvas.drawPath(
      innerPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
