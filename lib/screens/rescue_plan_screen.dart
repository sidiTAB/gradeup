import 'package:flutter/material.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/utils/constants.dart';
import 'package:gradeup/utils/gpa_calculator.dart';
import 'package:gradeup/widgets/rescue_card.dart';
import 'package:gradeup/widgets/rescue_impossible_section.dart';
import 'package:gradeup/widgets/rescue_target_card.dart';
import 'package:gradeup/widgets/too_few_courses_card.dart';

// Target-GPA slider + min grade per course. Shows impossible-state when target
// can't be reached even with AA in every remaining course.
class RescuePlanScreen extends StatefulWidget {
  final List<Course> courses;
  final double       targetGPA;
  final void Function(double) onTargetGPAChanged;

  const RescuePlanScreen({
    super.key,
    required this.courses,
    required this.targetGPA,
    required this.onTargetGPAChanged,
  });

  @override
  State<RescuePlanScreen> createState() => _RescuePlanScreenState();
}

class _RescuePlanScreenState extends State<RescuePlanScreen> {
  static const double _minTarget = 1.0;
  static const double _maxTarget = 4.0;

  late double _target;

  @override
  void initState() {
    super.initState();
    _target = widget.targetGPA.clamp(_minTarget, _maxTarget);
  }

  // Syncs local slider when parent changes targetGPA (e.g. Settings update).
  @override
  void didUpdateWidget(RescuePlanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetGPA != widget.targetGPA) {
      setState(() => _target = widget.targetGPA.clamp(_minTarget, _maxTarget));
    }
  }

  // local update only; parent notified on drag end
  void _setTarget(double value) {
    final rounded = ((value * 10).round() / 10).clamp(_minTarget, _maxTarget);
    setState(() => _target = rounded);
  }

  void _onSliderEnd(double _) {
    widget.onTargetGPAChanged(_target);
  }

  @override
  Widget build(BuildContext context) {
    final currentGPA    = GPACalculator.calculateGPA(widget.courses);
    final maxAchievable = GPACalculator.maxAchievableGPA(widget.courses);
    final isImpossible  = _target > maxAchievable + 0.001;
    final plan          = GPACalculator.rescuePlan(widget.courses, _target);
    // Nearest 0.1 step at or below maxAchievable (for "Adjust my target" button)
    final suggested = ((maxAchievable * 10).floorToDouble() / 10)
        .clamp(_minTarget, _maxTarget);
    // max indicator only makes sense with 5+ courses and at least one ungraded
    final showMaxIndicator = widget.courses.length >= kMinCoursesForGPA &&
        widget.courses.any((c) => !c.isGraded);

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
                  'Rescue plan',
                  style: TextStyle(
                    fontSize:   22,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary,
                    height:     1.2,
                  ),
                ),
              ),
            ),

            // Target GPA slider card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: RescueTargetCard(
                  target:           _target,
                  currentGPA:       currentGPA,
                  maxAchievable:    maxAchievable,
                  isImpossible:     isImpossible,
                  showMaxIndicator: showMaxIndicator,
                  onChanged:        _setTarget,
                  onChangeEnd:      _onSliderEnd,
                ),
              ),
            ),

            // Body: plan or impossible state
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                child: widget.courses.length < kMinCoursesForGPA
                    ? TooFewCoursesCard(
                        courseCount: widget.courses.length,
                        icon: Icons.school_outlined,
                      )
                    : AnimatedCrossFade(
                        duration:       const Duration(milliseconds: 300),
                        crossFadeState: isImpossible
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: _AchievableSection(plan: plan),
                        secondChild: RescueImpossibleSection(
                          maxAchievable: maxAchievable,
                          suggested:     suggested,
                          onAdjust:      () => _setTarget(suggested),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievableSection extends StatelessWidget {
  final List<RescueCourseResult> plan;

  const _AchievableSection({required this.plan});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plan.isEmpty)
            _AllGradedCard()
          else
            for (int i = 0; i < plan.length; i++) ...[
              RescueCard(result: plan[i]),
              if (i < plan.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _AllGradedCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        kRescueEasyBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'All your courses are graded. Add new courses to plan ahead.',
        style: TextStyle(
          fontSize:   14,
          fontWeight: FontWeight.w400,
          color:      AppColors.primary,
          height:     1.5,
        ),
      ),
    );
  }
}
