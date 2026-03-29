import 'package:flutter/material.dart';
import 'package:gradeup/models/grading_scale.dart';
import 'package:gradeup/theme/app_colors.dart';

class GradeChipButton extends StatelessWidget {
  final String       letter;
  final String       points;
  final bool         isSelected;
  final VoidCallback onTap;

  const GradeChipButton({
    super.key,
    required this.letter,
    required this.points,
    required this.isSelected,
    required this.onTap,
  });

  Color get _dotColor => GradingScale.gradeColor(letter);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color:        isSelected ? AppColors.primary : AppColors.cardWhite,
          border:       isSelected ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            // Small tier-color dot in top-left corner (unselected only)
            if (!isSelected)
              Positioned(
                top:  5,
                left: 5,
                child: Container(
                  width:  6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _dotColor,
                  ),
                ),
              ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    letter,
                    style: TextStyle(
                      fontSize:   14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    points,
                    style: TextStyle(
                      fontSize:   10,
                      fontWeight: FontWeight.w400,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.75)
                          : AppColors.textTertiary,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
