import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/widgets/onboarding_demo_card.dart';

// Onboarding screen shown on first launch.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  // Card: slide-in + fade-in
  // spring curve: cubic-bezier(0.34, 1.56, 0.64, 1)
  static const _springCurve = Cubic(0.34, 1.56, 0.64, 1.0);

  late final AnimationController _cardCtrl;
  late final Animation<double>   _cardOpacity;
  late final Animation<double>   _cardSlide;

  // Text block: fade up
  late final AnimationController _textCtrl;
  late final Animation<double>   _textOpacity;
  late final Animation<double>   _textSlide;

  // Button press state
  bool _buttonPressed = false;

  @override
  void initState() {
    super.initState();

    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _cardOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOut),
    );
    _cardSlide = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(parent: _cardCtrl, curve: _springCurve),
    );

    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut),
    );
    _textSlide = Tween<double>(begin: 12.0, end: 0.0).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut),
    );

    _cardCtrl.forward();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _textCtrl.forward();
    });
  }

  @override
  void dispose() {
    _cardCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // fills on mobile, scrolls on small windows
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                      child: _buildAnimatedCard(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: _buildTextBlock(),
                    ),
                  ],
                ),
              ),
            ),

            // Get started button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: _buildGetStartedButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCard() {
    return AnimatedBuilder(
      animation: _cardCtrl,
      builder: (context, child) {
        return Opacity(
          opacity: _cardOpacity.value,
          child: Transform.translate(
            offset: Offset(0, _cardSlide.value),
            // card tilted −2.5°
            child: Transform.rotate(
              angle: -2.5 * math.pi / 180,
              child: child,
            ),
          ),
        );
      },
      child: const OnboardingDemoCard(),
    );
  }

  Widget _buildTextBlock() {
    return AnimatedBuilder(
      animation: _textCtrl,
      builder: (context, child) {
        return Opacity(
          opacity: _textOpacity.value,
          child: Transform.translate(
            offset: Offset(0, _textSlide.value),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Stop guessing your GPA.',
            style: TextStyle(
              fontSize:   26,
              fontWeight: FontWeight.w700,
              color:      AppColors.textPrimary,
              height:     1.25,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Set your target. See what you need.',
            style: TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.w400,
              color:      AppColors.textSecondary,
              height:     1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGetStartedButton() {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _buttonPressed = true),
      onTapUp:     (_) {
        setState(() => _buttonPressed = false);
        widget.onComplete();
      },
      onTapCancel: () => setState(() => _buttonPressed = false),
      child: AnimatedScale(
        scale:    _buttonPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width:  double.infinity,
          height: 50,
          decoration: BoxDecoration(
            color:        AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              'Get started',
              style: TextStyle(
                fontSize:      15,
                fontWeight:    FontWeight.w600,
                color:         Colors.white,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
