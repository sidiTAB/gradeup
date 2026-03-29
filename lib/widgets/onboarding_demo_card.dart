import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

class OnboardingDemoCard extends StatelessWidget {
  const OnboardingDemoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        color:        AppColors.cardWhite,
        border:       Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '3.24',
            style: TextStyle(
              fontSize:   40,
              fontWeight: FontWeight.w700,
              color:      AppColors.textPrimary,
              height:     1.0,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Current GPA',
            style: TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w400,
              color:      AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Target',
                style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w400,
                  color:      AppColors.textSecondary,
                ),
              ),
              Text(
                '3.50',
                style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w600,
                  color:      AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Static progress bar (3.24 / 3.50 ≈ 92.6%)
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: SizedBox(
              height: 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: AppColors.border),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.926,
                      child: Container(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
