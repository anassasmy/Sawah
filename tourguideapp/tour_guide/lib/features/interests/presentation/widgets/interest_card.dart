import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/interests_repository.dart';

/// A tappable card with an emoji and a label. Animates when selected
/// (Flutter Advanced - Session 7: AnimatedContainer).
class InterestCard extends StatelessWidget {
  const InterestCard({
    super.key,
    required this.interest,
    required this.selected,
    required this.onTap,
  });

  final Interest interest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? highlight.withAlpha(isDark ? 40 : 18) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? highlight : theme.dividerColor,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.1 : 1,
                    duration: const Duration(milliseconds: 220),
                    child: Text(interest.emoji, style: const TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    interest.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: theme.textTheme.labelLarge?.copyWith(fontSize: 13, height: 1.3),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: highlight, shape: BoxShape.circle),
                  child: Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: isDark ? AppColors.primary : Colors.white,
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
