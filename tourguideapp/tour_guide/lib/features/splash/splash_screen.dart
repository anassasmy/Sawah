import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/photo_background.dart';
import '../auth/logic/auth_cubit.dart';
import '../countries/logic/country_cubit.dart';
import '../favourites/logic/favourites_cubit.dart';
import '../interests/logic/interests_cubit.dart';
import '../plan/logic/plan_cubit.dart';

/// Screen 1: logo and app name for 2 seconds, then the login screen
/// (or Home directly if the user is already logged in).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _splashDuration = Duration(seconds: 2);

  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // Start the fade-in right after the first frame (Flutter Advanced - Session 7).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    Future.delayed(_splashDuration, _goNext);
  }

  /// Logged-in users (Firebase remembers them) go to the first step they
  /// haven't done yet: Country, then Interests, then Home.
  Future<void> _goNext() async {
    if (!mounted) return;
    if (!context.read<AuthCubit>().isLoggedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.auth);
      return;
    }
    final country = context.read<CountryCubit>();
    final interests = context.read<InterestsCubit>();
    // Each account has its own country, interests, Favourites and plan.
    context.read<PlanCubit>().reset();
    final favourites = context.read<FavouritesCubit>();
    await Future.wait([country.load(), interests.load(), favourites.load()]);
    if (!mounted) return;
    final next = country.state == null
        ? AppRoutes.country
        : interests.hasSelection
            ? AppRoutes.home
            : AppRoutes.interests;
    Navigator.pushReplacementNamed(context, next);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const PhotoBackground(
              image: 'assets/images/splash.jpg',
              darken: [0.15, 0.35, 0.75],
            ),
            Center(
              child: AnimatedOpacity(
                opacity: _visible ? 1 : 0,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: _visible ? Offset.zero : const Offset(0, 0.08),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 84),
                      const SizedBox(height: 20),
                      const Text(
                        'Tour Guide',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Discover places worth the journey',
                        style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 56,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
