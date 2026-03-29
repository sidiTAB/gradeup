import 'package:flutter/material.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/screens/add_course_screen.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/utils/constants.dart';
import 'package:gradeup/utils/gpa_calculator.dart';
import 'package:gradeup/widgets/course_card.dart';
import 'package:gradeup/widgets/gpa_card.dart';
import 'package:gradeup/widgets/no_courses_card.dart';
import 'package:gradeup/widgets/status_badge.dart';

// GPA card + course list. Courses are tap-to-edit, swipe-left-to-delete.
class DashboardScreen extends StatelessWidget {
  final List<Course>          courses;
  final double                targetGPA;
  final void Function(Course) onAddCourse;
  final void Function(Course) onEditCourse;
  final void Function(String) onDeleteCourse;

  const DashboardScreen({
    super.key,
    required this.courses,
    required this.targetGPA,
    required this.onAddCourse,
    required this.onEditCourse,
    required this.onDeleteCourse,
  });

  double get _currentGPA       => GPACalculator.calculateGPA(courses);
  // requires 5+ courses AND at least one graded
  bool   get _hasGradedCourses =>
      courses.length >= kMinCoursesForGPA && courses.any((c) => c.isGraded);

  double get _targetPercent =>
      targetGPA > 0 ? (_currentGPA / targetGPA).clamp(0.0, 1.0) : 0.0;

  StatusLevel get _status => gpaStatusLevel(
        _currentGPA,
        targetGPA,
        courseCount: courses.length,
      );

  String get _statusNote {
    if (courses.length < kMinCoursesForGPA) {
      return 'Add at least 5 courses. A typical semester has 6–8.'
          ' You have ${courses.length} so far.';
    }
    if (!_hasGradedCourses)   return 'Grade your courses to see your GPA';
    final gap = targetGPA - _currentGPA;
    if (gap <= 0)             return "You're at your target.";
    if (gap < 0.5)            return 'Need B+ avg in remaining courses';
    return 'Check your rescue plan';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: const _Header(),
              ),
            ),

            // GPA card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: GPACard(
                  currentGPA:      _currentGPA,
                  targetGPA:       targetGPA,
                  targetPercent:   _targetPercent,
                  status:          _status,
                  statusNote:      _statusNote,
                  gpaDisplayValue: _hasGradedCourses ? null : '—',
                ),
              ),
            ),

            // Courses header — shown only when list is non-empty
            if (courses.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _CoursesHeader(
                    onAdd: () => showAddCourseSheet(context, onSave: onAddCourse),
                  ),
                ),
              ),

            // Course list OR empty state
            if (courses.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  // Larger top gap when header is absent
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                  child: NoCoursesCard(
                    onAdd: () => showAddCourseSheet(context, onSave: onAddCourse),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) =>
                        _buildCourseItem(context, courses[i], i),
                    childCount: courses.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseItem(BuildContext context, Course course, int index) {
    return Padding(
      // Gap between cards; no gap after the last one
      padding: EdgeInsets.only(
          bottom: index < courses.length - 1 ? 10.0 : 0.0),
      child: Dismissible(
        key:            ValueKey(course.id),
        direction:      DismissDirection.endToStart,
        confirmDismiss: (_) => _confirmDelete(context, course.name),
        onDismissed:    (_) => onDeleteCourse(course.id),
        background:     _DeleteBackground(),
        child: GestureDetector(
          onTap: () => showAddCourseSheet(
            context,
            existing: course,
            onSave:   onEditCourse,
            onDelete: () => onDeleteCourse(course.id),
          ),
          child: CourseCard(course: course),
        ),
      ),
    );
  }

  /// Shows a confirmation dialog. Returns true = confirm delete, false = cancel.
  Future<bool?> _confirmDelete(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Remove course?',
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
        ),
        content: Text(
          '"$name" will be removed from your course list.',
          style: const TextStyle(
              fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove',
                style: TextStyle(
                    color: AppColors.dangerRed,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// Header

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Dashboard',
      style: TextStyle(
        fontSize:   22,
        fontWeight: FontWeight.w600,
        color:      AppColors.textPrimary,
        height:     1.1,
      ),
    );
  }
}

// Courses section header

class _CoursesHeader extends StatelessWidget {
  final VoidCallback onAdd;
  const _CoursesHeader({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Courses',
          style: TextStyle(
            fontSize:   16,
            fontWeight: FontWeight.w600,
            color:      AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: onAdd,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text(
              '+ Add',
              style: TextStyle(
                fontSize:   14,
                fontWeight: FontWeight.w500,
                color:      AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Delete swipe background

class _DeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding:   const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color:        AppColors.dangerLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.delete_outline, color: AppColors.dangerRed, size: 20),
          SizedBox(height: 2),
          Text(
            'Delete',
            style: TextStyle(
              fontSize:   11,
              fontWeight: FontWeight.w500,
              color:      AppColors.dangerRed,
            ),
          ),
        ],
      ),
    );
  }
}
