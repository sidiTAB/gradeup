import 'package:flutter/material.dart';
import 'package:gradeup/models/course.dart';
import 'package:gradeup/models/grading_scale.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/widgets/grade_chip_button.dart';
import 'package:gradeup/widgets/not_graded_chip.dart';

class AddCourseSheet extends StatefulWidget {
  final void Function(Course) onSave;
  final Course?      existing;
  final VoidCallback? onDelete;

  const AddCourseSheet({
    super.key,
    required this.onSave,
    this.existing,
    this.onDelete,
  });

  @override
  State<AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<AddCourseSheet> {
  late final TextEditingController _nameCtrl;
  late int     _credits;
  late String? _grade;

  bool get _isEdit  => widget.existing != null;
  bool get _canSave => _nameCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _credits  = widget.existing?.credits ?? 3;
    _grade    = widget.existing?.letterGrade;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final course = Course(
      id:          _isEdit
          ? widget.existing!.id
          : DateTime.now().microsecondsSinceEpoch.toString(),
      name:        name,
      credits:     _credits,
      letterGrade: _grade,
    );
    widget.onSave(course);
    Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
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
          '"${widget.existing!.name}" will be removed.',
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
    if (ok == true && mounted) {
      widget.onDelete?.call();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color:        AppColors.cardWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset + 32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize:       MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DragHandle(),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEdit ? 'Edit course' : 'Add course',
                    style: const TextStyle(
                      fontSize:   18,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      width: 28, height: 28,
                      child: Center(
                        child: Icon(Icons.close,
                            size: 20, color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 1. Course name
                  const _FieldLabel('Course name'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameCtrl,
                    onChanged:  (_) => setState(() {}),
                    autofocus:  !_isEdit,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText:  'e.g. Mathematics III',
                      hintStyle: const TextStyle(
                          color: AppColors.textTertiary, fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 0),
                      constraints: const BoxConstraints(minHeight: 48),
                      filled:    true,
                      fillColor: AppColors.cardWhite,
                      border:        _border(AppColors.border),
                      enabledBorder: _border(AppColors.border),
                      focusedBorder: _border(AppColors.primary, width: 1.5),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 2. Credit hours
                  const _FieldLabel('Credit hours'),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(6, (i) {
                      final c      = i + 1;
                      final active = _credits == c;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i < 5 ? 8.0 : 0.0),
                          child: _CreditChip(
                            label:      '$c',
                            isSelected: active,
                            onTap:      () => setState(() => _credits = c),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // 3. Grade
                  const _FieldLabel('Current grade'),
                  const SizedBox(height: 8),
                  // 4-column grid
                  GridView.builder(
                    shrinkWrap:  true,
                    physics:     const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:   4,
                      mainAxisSpacing:  8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.6,
                    ),
                    itemCount: GradingScale.letters.length,
                    itemBuilder: (_, i) {
                      final letter = GradingScale.letters[i];
                      final pts =
                          GradingScale.pointsFor(letter).toStringAsFixed(1);
                      return GradeChipButton(
                        letter:     letter,
                        points:     pts,
                        isSelected: _grade == letter,
                        onTap:      () => setState(() => _grade = letter),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  NotGradedChip(
                    isSelected: _grade == null,
                    onTap:      () => setState(() => _grade = null),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _SaveButton(
                label:   _isEdit ? 'Update course' : 'Save course',
                enabled: _canSave,
                onTap:   _canSave ? _save : null,
              ),
            ),

            if (_isEdit && widget.onDelete != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: GestureDetector(
                  onTap: _confirmDelete,
                  child: const SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        'Delete course',
                        style: TextStyle(
                          fontSize:   14,
                          fontWeight: FontWeight.w500,
                          color:      AppColors.dangerRed,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.0}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide:   BorderSide(color: color, width: width),
      );
}

class _CreditChip extends StatelessWidget {
  final String       label;
  final bool         isSelected;
  final VoidCallback onTap;

  const _CreditChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 40,
        decoration: BoxDecoration(
          color:        isSelected ? AppColors.primary : AppColors.surface,
          border:       isSelected ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize:   14,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final String       label;
  final bool         enabled;
  final VoidCallback? onTap;

  const _SaveButton({
    required this.label,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 50,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : const Color(0xFFB8DDD5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize:      15,
              fontWeight:    FontWeight.w600,
              color:         Colors.white,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Center(
        child: Container(
          width:  36,
          height: 4,
          decoration: BoxDecoration(
            color:        const Color(0xFFD4D4D0),
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize:   13,
        fontWeight: FontWeight.w500,
        color:      AppColors.textSecondary,
      ),
    );
  }
}
