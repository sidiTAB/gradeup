import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/widgets/settings_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final double       defaultTargetGPA;
  final void Function(double) onSetDefaultTargetGPA;
  final VoidCallback onResetAll;

  const SettingsScreen({
    super.key,
    required this.defaultTargetGPA,
    required this.onSetDefaultTargetGPA,
    required this.onResetAll,
  });

  // Dialogs

  /// Opens an AlertDialog with a live-updating slider (1.0 – 4.0, step 0.1).
  void _openGPADialog(BuildContext context) {
    double temp = defaultTargetGPA;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          title: const Text(
            'Default target GPA',
            style: TextStyle(
              fontSize:   17,
              fontWeight: FontWeight.w600,
              color:      AppColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Sets the starting target on your Rescue plan.',
                style: TextStyle(
                  fontSize: 13,
                  color:    AppColors.textSecondary,
                  height:   1.4,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                temp.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize:   28,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.primary,
                  height:     1.0,
                ),
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(ctx).copyWith(
                  trackHeight:        4,
                  activeTrackColor:   AppColors.primary,
                  inactiveTrackColor: AppColors.border,
                  overlayShape:       SliderComponentShape.noOverlay,
                  thumbColor:         AppColors.primary,
                ),
                child: Slider(
                  min:       1.0,
                  max:       4.0,
                  divisions: 30,
                  value:     temp,
                  onChanged: (v) => setDialogState(
                      () => temp = ((v * 10).round() / 10)),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('1.0',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textTertiary)),
                  Text('4.0',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textTertiary)),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () {
                onSetDefaultTargetGPA(temp);
                Navigator.pop(ctx);
              },
              child: const Text('Save',
                  style: TextStyle(
                      color:      AppColors.primary,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Reset all data?',
          style: TextStyle(
            fontSize:   17,
            fontWeight: FontWeight.w600,
            color:      AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Your courses, target GPA, and settings will be cleared.'
          " This can't be undone.",
          style: TextStyle(
            fontSize: 14,
            color:    AppColors.textSecondary,
            height:   1.55,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              onResetAll();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Yes, reset everything',
              style: TextStyle(
                  color:      AppColors.dangerRed,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Text(
                  'Settings',
                  style: TextStyle(
                    fontSize:   22,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary,
                    height:     1.2,
                  ),
                ),
              ),

              const SettingsSectionLabel('Target'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SettingsCard(
                  children: [
                    SettingsRow(
                      label: 'Default target GPA',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            defaultTargetGPA.toStringAsFixed(2),
                            style: const TextStyle(
                              fontSize: 14,
                              color:    AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right,
                            size:  18,
                            color: AppColors.textTertiary,
                          ),
                        ],
                      ),
                      onTap: () => _openGPADialog(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const SettingsSectionLabel('Data'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SettingsCard(
                  children: [
                    SettingsRow(
                      label:         'Reset all data',
                      isDestructive: true,
                      trailing: const Icon(
                        Icons.delete_outline,
                        size:  16,
                        color: AppColors.dangerRed,
                      ),
                      onTap: () => _showResetDialog(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const SettingsSectionLabel('About'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SettingsCard(
                  children: [
                    SettingsRow(
                      label: 'GradeUp',
                      labelWeight: FontWeight.w500,
                      trailing: const Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 14,
                          color:    AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
