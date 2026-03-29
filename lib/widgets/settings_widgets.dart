import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

class SettingsSectionLabel extends StatelessWidget {
  final String text;
  const SettingsSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize:      11,
          fontWeight:    FontWeight.w600,
          color:         AppColors.textTertiary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const SettingsCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        AppColors.cardWhite,
        border:       Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class SettingsRow extends StatelessWidget {
  final String       label;
  final FontWeight   labelWeight;
  final bool         isDestructive;
  final Widget?      trailing;
  final VoidCallback? onTap;

  const SettingsRow({
    super.key,
    required this.label,
    this.labelWeight   = FontWeight.w400,
    this.isDestructive = false,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding:     const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color:       Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize:   14,
                fontWeight: labelWeight,
                color: isDestructive
                    ? AppColors.dangerRed
                    : AppColors.textPrimary,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}
