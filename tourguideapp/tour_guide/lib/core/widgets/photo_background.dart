import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A full-bleed photo with a dark gradient on top, so white text stays readable.
/// [image] can be an asset path ('assets/...') or an internet link ('https://...').
/// While a photo loads, or if it fails, a teal gradient is shown instead.
class PhotoBackground extends StatelessWidget {
  const PhotoBackground({
    super.key,
    required this.image,
    this.darken = const [0.05, 0.35, 0.85],
  });

  final String image;

  /// How dark the overlay is at the top, middle and bottom (0 = clear, 1 = black).
  final List<double> darken;

  static const _fallback = DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF4E7A7E), AppColors.primary],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final photo = image.startsWith('http')
        ? Image.network(
            image,
            fit: BoxFit.cover,
            // Fades the photo in once it has loaded.
            frameBuilder: (_, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded) return child;
              return AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 400),
                child: child,
              );
            },
            errorBuilder: (_, __, ___) => _fallback,
          )
        : Image.asset(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback);

    return Stack(
      fit: StackFit.expand,
      children: [
        _fallback,
        photo,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                for (final value in darken) Colors.black.withAlpha((value * 255).round()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
