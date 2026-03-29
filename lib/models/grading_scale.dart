import 'package:flutter/material.dart';

// Turkish scale: AA=4.0, BA=3.5, BB=3.0, CB=2.5, CC=2.0, DC=1.5, DD=1.0, FD=0.5, FF=0.0
class GradingScale {
  GradingScale._();

  // highest → lowest
  static const List<String> letters = [
    'AA', 'BA', 'BB', 'CB', 'CC', 'DC', 'DD', 'FD', 'FF',
  ];

  static const Map<String, double> points = {
    'AA': 4.0,
    'BA': 3.5,
    'BB': 3.0,
    'CB': 2.5,
    'CC': 2.0,
    'DC': 1.5,
    'DD': 1.0,
    'FD': 0.5,
    'FF': 0.0,
  };

  static const double maxGPA = 4.0;

  // 0.0 for null or unknown grade.
  static double pointsFor(String? letter) {
    if (letter == null) return 0.0;
    return points[letter] ?? 0.0;
  }

  /// Returns the grade one step above [letter], or null if already at AA.
  ///
  /// Example: nextGradeUp('BB') → 'BA'
  static String? nextGradeUp(String letter) {
    final idx = letters.indexOf(letter);
    if (idx <= 0) return null; // already at AA, or letter not found
    return letters[idx - 1];
  }

  /// Returns the display color for a grade letter:
  ///   - null / ungraded → gray  (#A3A39E)
  ///   - ≥ 3.0 (AA/BA/BB) → teal  (#0D9373)
  ///   - ≥ 2.0 (CB/CC)    → amber (#C08A20)
  ///   - < 2.0 (DC/DD/FD/FF) → red (#C43C3C)
  static Color gradeColor(String? letterGrade) {
    if (letterGrade == null) return const Color(0xFFA3A39E);
    final pts = pointsFor(letterGrade);
    if (pts >= 3.0) return const Color(0xFF0D9373);
    if (pts >= 2.0) return const Color(0xFFC08A20);
    return const Color(0xFFC43C3C);
  }
}
