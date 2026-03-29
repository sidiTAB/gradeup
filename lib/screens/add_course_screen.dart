import 'package:flutter/material.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/widgets/add_course_sheet.dart';

// existing = edit mode, onDelete = show delete button
void showAddCourseSheet(
  BuildContext context, {
  required void Function(Course) onSave,
  Course?       existing,
  VoidCallback? onDelete,
}) {
  showModalBottomSheet<void>(
    context:            context,
    isScrollControlled: true,
    backgroundColor:    Colors.transparent,
    // slide-up easing: cubic(0.32, 0.72, 0, 1)
    transitionAnimationController: AnimationController(
      vsync: Navigator.of(context),
      duration: const Duration(milliseconds: 320),
    ),
    builder: (_) => AddCourseSheet(
      onSave:   onSave,
      existing: existing,
      onDelete: onDelete,
    ),
  );
}
