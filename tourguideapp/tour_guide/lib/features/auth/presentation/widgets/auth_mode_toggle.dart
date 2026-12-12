import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// "Log in | Sign up" switch with a sliding pill (implicit animation: AnimatedAlign).
class AuthModeToggle extends StatelessWidget {
  const AuthModeToggle({super.key, required this.isLogin, required this.onChanged});

  final bool isLogin;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? AppColors.darkSurface : AppColors.chip;
    final pillColor = isDark ? AppColors.accent : AppColors.primary;
    final selectedText = isDark ? AppColors.primary : Colors.white;
    final unselectedText = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: isLogin ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _option('Log in', selected: isLogin, onTap: () => onChanged(true),
                  selectedText: selectedText, unselectedText: unselectedText),
              _option('Sign up', selected: !isLogin, onTap: () => onChanged(false),
                  selectedText: selectedText, unselectedText: unselectedText),
            ],
          ),
        ],
      ),
    );
  }

  Widget _option(
    String label, {
    required bool selected,
    required VoidCallback onTap,
    required Color selectedText,
    required Color unselectedText,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? selectedText : unselectedText,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
