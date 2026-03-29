import 'package:gradeup/models/course.dart';
import 'package:gradeup/models/grading_scale.dart';

// Return types

/// Difficulty tier for a rescue plan entry.
enum RescueTier { easy, stretch, hard }

/// Result for a single ungraded course in the rescue plan.
class RescueCourseResult {
  final Course course;
  final String requiredGrade; // minimum grade letter needed to hit target GPA
  final RescueTier tier;
  final String message;
  final bool impossible; // true when target is unreachable even with AA

  const RescueCourseResult({
    required this.course,
    required this.requiredGrade,
    required this.tier,
    required this.message,
    this.impossible = false,
  });
}

/// Result for a single course in the impact ranker.
class ImpactResult {
  final Course course;
  final int rank;
  final double weightPercent; // credits / totalCredits × 100
  final double gpaDelta;      // GPA gain if this course's grade improves one step
  final bool isTop;           // true for rank == 1

  const ImpactResult({
    required this.course,
    required this.rank,
    required this.weightPercent,
    required this.gpaDelta,
    required this.isTop,
  });
}

// Private helper

class _ImpactRaw {
  final Course course;
  final double weightPercent;
  final double gpaDelta;
  const _ImpactRaw({
    required this.course,
    required this.weightPercent,
    required this.gpaDelta,
  });
}

// Calculator

/// Handles all GPA math: current GPA, max achievable, rescue plan, impact ranking.
class GPACalculator {
  GPACalculator._();

  // GPA = Σ(gradePoints × credits) / Σ(credits); 0.0 if none graded.
  static double calculateGPA(List<Course> courses) {
    final graded = courses.where((c) => c.isGraded).toList();
    if (graded.isEmpty) return 0.0;

    final totalPoints =
        graded.fold<double>(0.0, (sum, c) => sum + c.gradePoints * c.credits);
    final totalCredits = graded.fold<int>(0, (sum, c) => sum + c.credits);

    return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
  }

  // max achievable GPA assuming AA on all ungraded courses
  static double maxAchievableGPA(List<Course> courses) {
    final graded   = courses.where((c) => c.isGraded).toList();
    final ungraded = courses.where((c) => !c.isGraded).toList();

    final earnedPoints =
        graded.fold<double>(0.0, (sum, c) => sum + c.gradePoints * c.credits);
    final gradedCredits    = graded.fold<int>(0, (sum, c) => sum + c.credits);
    final remainingCredits = ungraded.fold<int>(0, (sum, c) => sum + c.credits);
    final totalCredits     = gradedCredits + remainingCredits;

    if (totalCredits == 0) return GradingScale.maxGPA;
    return (earnedPoints + GradingScale.maxGPA * remainingCredits) / totalCredits;
  }

  // Min grade per ungraded course to hit targetGPA.
  // Assumes all other ungraded courses earn AA (strictest case per course).
  static List<RescueCourseResult> rescuePlan(
    List<Course> courses,
    double targetGPA,
  ) {
    final ungraded = courses.where((c) => !c.isGraded).toList();
    final graded   = courses.where((c) => c.isGraded).toList();

    final earnedPoints =
        graded.fold<double>(0.0, (sum, c) => sum + c.gradePoints * c.credits);
    final totalCredits    = courses.fold<int>(0, (sum, c) => sum + c.credits);
    final ungradedCredits = ungraded.fold<int>(0, (sum, c) => sum + c.credits);
    final requiredTotal   = targetGPA * totalCredits;

    return ungraded.map((course) {
      final otherCredits = ungradedCredits - course.credits;
      final requiredPts  = requiredTotal - earnedPoints - GradingScale.maxGPA * otherCredits;
      final reqPerCredit = course.credits > 0 ? requiredPts / course.credits : 999.0;

      // FF→AA: first grade that meets reqPerCredit
      String needed = 'AA';
      for (final letter in GradingScale.letters.reversed) {
        if (GradingScale.pointsFor(letter) >= reqPerCredit - 0.01) {
          needed = letter;
          break;
        }
      }

      final bool impossible = reqPerCredit > GradingScale.maxGPA + 0.01;

      final RescueTier tier;
      final String message;

      // AA→hard, BA/BB→stretch, CB/CC and below→easy
      final neededPts = GradingScale.pointsFor(needed);

      if (impossible) {
        tier    = RescueTier.hard;
        message = 'Even AA may not be enough — boost other courses too';
      } else if (reqPerCredit <= 0) {
        tier    = RescueTier.easy;
        message = 'Any passing grade is enough here.';
      } else if (neededPts >= 4.0) {
        tier    = RescueTier.hard;
        message = 'Needs your full attention.';
      } else if (neededPts >= 3.0) {
        tier    = RescueTier.stretch;
        message = 'This one needs solid effort';
      } else {
        tier    = RescueTier.easy;
        message = 'Any passing grade is enough here.';
      }

      return RescueCourseResult(
        course: course,
        requiredGrade: needed,
        tier: tier,
        message: message,
        impossible: impossible,
      );
    }).toList();
  }

  // Ranks courses by GPA gain from one grade step up.
  // Graded: simulate bump. Ungraded: estimate 0.35 × (credits/total).
  static List<ImpactResult> impactRanker(List<Course> courses) {
    if (courses.isEmpty) return [];

    final totalCredits = courses.fold<int>(0, (sum, c) => sum + c.credits);
    if (totalCredits == 0) return [];

    final currentGPA = calculateGPA(courses);

    final rawResults = courses.map((course) {
      final weightPercent = (course.credits / totalCredits) * 100;
      double gpaDelta;

      if (course.isGraded) {
        final nextGrade = GradingScale.nextGradeUp(course.letterGrade!);
        if (nextGrade != null) {
          // Build list with this course's grade bumped up one step.
          final modified = courses
              .map((c) => c.id == course.id ? c.copyWith(letterGrade: nextGrade) : c)
              .toList();
          gpaDelta = calculateGPA(modified) - currentGPA;
        } else {
          gpaDelta = 0.0; // already at AA
        }
      } else {
        // Ungraded: estimate from credit weight.
        gpaDelta = 0.35 * (course.credits / totalCredits);
      }

      return _ImpactRaw(
        course: course,
        weightPercent: weightPercent,
        gpaDelta: gpaDelta,
      );
    }).toList();

    rawResults.sort((a, b) => b.gpaDelta.compareTo(a.gpaDelta));

    return rawResults.asMap().entries.map((entry) {
      final i = entry.key;
      final r = entry.value;
      return ImpactResult(
        course: r.course,
        rank: i + 1,
        weightPercent: r.weightPercent,
        gpaDelta: r.gpaDelta,
        isTop: i == 0,
      );
    }).toList();
  }
}
