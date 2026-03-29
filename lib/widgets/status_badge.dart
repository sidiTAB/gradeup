import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/utils/constants.dart';

enum StatusLevel {
  insufficient,   // fewer than 2 courses — not enough data
  onTrack,        // current GPA >= target
  rescuePossible, // gap < 0.5
  atRisk,         // gap >= 0.5
}

// < kMinCoursesForGPA → insufficient regardless of GPA.
StatusLevel gpaStatusLevel(
  double currentGPA,
  double targetGPA, {
  int courseCount = 0,
}) {
  if (courseCount < kMinCoursesForGPA) return StatusLevel.insufficient;
  final gap = targetGPA - currentGPA;
  if (gap <= 0)   return StatusLevel.onTrack;
  if (gap < 0.5)  return StatusLevel.rescuePossible;
  return StatusLevel.atRisk;
}

class StatusBadge extends StatelessWidget {
  final StatusLevel level;

  const StatusBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:        _backgroundColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize:   12,
          fontWeight: FontWeight.w500,
          color:      _textColor,
        ),
      ),
    );
  }

  String get _label {
    switch (level) {
      case StatusLevel.insufficient:   return 'Add more courses';
      case StatusLevel.onTrack:        return 'On track!';
      case StatusLevel.rescuePossible: return 'Rescue possible';
      case StatusLevel.atRisk:         return 'Focus needed';
    }
  }

  Color get _backgroundColor {
    switch (level) {
      case StatusLevel.insufficient:   return AppColors.border;       // gray
      case StatusLevel.onTrack:        return AppColors.primaryLight; // teal
      case StatusLevel.rescuePossible: return AppColors.primaryLight; // teal
      case StatusLevel.atRisk:         return AppColors.warningLight; // amber
    }
  }

  Color get _textColor {
    switch (level) {
      case StatusLevel.insufficient:   return AppColors.textTertiary; // gray
      case StatusLevel.onTrack:        return AppColors.primary;      // teal
      case StatusLevel.rescuePossible: return AppColors.primary;      // teal
      case StatusLevel.atRisk:         return AppColors.warningAmber; // amber
    }
  }
}
