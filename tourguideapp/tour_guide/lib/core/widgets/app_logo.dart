import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Placeholder logo until the real one is chosen.
/// To use a real logo later, replace the Icon with Image.asset('assets/images/logo.png').
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(Icons.explore_rounded, color: AppColors.primary, size: size * 0.56),
    );
  }
}
