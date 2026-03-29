import 'package:flutter/material.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/utils/constants.dart';
import 'package:gradeup/utils/gpa_calculator.dart';
import 'package:gradeup/widgets/impact_card.dart';
import 'package:gradeup/widgets/too_few_courses_card.dart';

// Ranks courses by GPA delta from one grade step up. Min 5 courses.
class ImpactRankerScreen extends StatefulWidget {
  final List<Course> courses;

  const ImpactRankerScreen({
    super.key,
    required this.courses,
  });

  @override
  State<ImpactRankerScreen> createState() => _ImpactRankerScreenState();
}

class _ImpactRankerScreenState extends State<ImpactRankerScreen> {
  bool _barMounted = false;

  @override
  void initState() {
    super.initState();
    // brief delay so bar animations are visible on first paint
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) setState(() => _barMounted = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ranked = GPACalculator.impactRanker(widget.courses);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: const Text(
                  'Impact ranker',
                  style: TextStyle(
                    fontSize:   22,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary,
                    height:     1.2,
                  ),
                ),
              ),
            ),

            if (ranked.length < kMinCoursesForGPA) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TooFewCoursesCard(
                    courseCount: widget.courses.length,
                    icon: Icons.bar_chart_rounded,
                  ),
                ),
              ),
            ] else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: EdgeInsets.only(
                          bottom: i < ranked.length - 1 ? 10.0 : 0.0),
                      child: ImpactCard(
                        result:     ranked[i],
                        barMounted: _barMounted,
                      ),
                    ),
                    childCount: ranked.length,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
