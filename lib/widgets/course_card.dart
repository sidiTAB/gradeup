import 'package:flutter/material.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/models/grading_scale.dart';
import 'package:gradeup/theme/app_colors.dart';

class CourseCard extends StatelessWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${course.credits} ${course.credits == 1 ? 'credit' : 'credits'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                course.isGraded ? course.letterGrade! : '—',
                style: TextStyle(
                  fontSize: course.isGraded ? 16 : 15,
                  fontWeight: course.isGraded ? FontWeight.w600 : FontWeight.w400,
                  color: _gradeColor(course.letterGrade),
                  height: 1.2,
                ),
              ),
              if (!course.isGraded)
                const Text(
                  'In progress',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _gradeColor(String? grade) => GradingScale.gradeColor(grade);
}
