import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_background.dart';
import '../../countries/logic/country_cubit.dart';
import '../../favourites/logic/favourites_cubit.dart';
import '../../interests/logic/interests_cubit.dart';
import '../../plan/logic/plan_cubit.dart';
import '../logic/auth_cubit.dart';
import '../logic/auth_state.dart';
import 'widgets/auth_mode_toggle.dart';

/// Screen 2: Log in or Sign up with email and password.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLogin = true;

  // Errors appear after the first submit, then update while the user types.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _switchMode(bool isLogin) {
    if (isLogin == _isLogin) return;
    _confirmController.clear();
    setState(() => _isLogin = isLogin);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    final cubit = context.read<AuthCubit>();
    final email = _emailController.text;
    final password = _passwordController.text;
    _isLogin ? cubit.login(email, password) : cubit.signUp(email, password);
  }

  Future<void> _onStateChanged(BuildContext context, AuthState state) async {
    if (state is AuthAuthenticated) {
      // First time: Country -> Interests -> Home. Returning users skip what they already picked.
      final country = context.read<CountryCubit>();
      final interests = context.read<InterestsCubit>();
      // Each account has its own country, interests, Favourites and plan.
      context.read<PlanCubit>().reset();
      final favourites = context.read<FavouritesCubit>();
      await Future.wait([country.load(), interests.load(), favourites.load()]);
      if (!context.mounted) return;
      final next = country.state == null
          ? AppRoutes.country
          : interests.hasSelection
              ? AppRoutes.home
              : AppRoutes.interests;
      Navigator.pushReplacementNamed(context, next);
    } else if (state is AuthFailure) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // 36% of the screen, but never so short that the header text gets cut off.
    final headerHeight = (MediaQuery.sizeOf(context).height * 0.36).clamp(270.0, 360.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return SingleChildScrollView(
              child: Column(
                children: [
                  _Header(height: headerHeight),
                  // The form panel slides up over the photo, like a bottom sheet.
                  Transform.translate(
                    offset: const Offset(0, -32),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _autovalidate,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AuthModeToggle(isLogin: _isLogin, onChanged: _switchMode),
                            const SizedBox(height: 24),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Column(
                                key: ValueKey(_isLogin),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isLogin ? 'Welcome back' : 'Create your account',
                                    style: textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isLogin
                                        ? 'Log in to continue exploring.'
                                        : 'Sign up to save the places you love.',
                                    style: textTheme.bodySmall?.copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            AppTextField(
                              label: 'Email',
                              hint: 'you@example.com',
                              icon: Icons.mail_outline_rounded,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: Validators.email,
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              label: 'Password',
                              hint: 'At least 6 characters',
                              icon: Icons.lock_outline_rounded,
                              controller: _passwordController,
                              isPassword: true,
                              textInputAction:
                                  _isLogin ? TextInputAction.done : TextInputAction.next,
                              validator: Validators.password,
                              onSubmitted: _isLogin ? (_) => _submit() : null,
                            ),
                            // Confirm password only appears in Sign up mode.
                            AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              child: _isLogin
                                  ? const SizedBox(width: double.infinity)
                                  : Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: AppTextField(
                                        label: 'Confirm password',
                                        hint: 'Type your password again',
                                        icon: Icons.lock_outline_rounded,
                                        controller: _confirmController,
                                        isPassword: true,
                                        textInputAction: TextInputAction.done,
                                        validator: Validators.confirmPassword(
                                          () => _passwordController.text,
                                        ),
                                        onSubmitted: (_) => _submit(),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 28),
                            AppButton(
                              label: _isLogin ? 'Log in' : 'Create account',
                              icon: Icons.arrow_forward_rounded,
                              isLoading: isLoading,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isLogin
                                      ? "Don't have an account?"
                                      : 'Already have an account?',
                                  style: textTheme.bodySmall?.copyWith(fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: isLoading ? null : () => _switchMode(!_isLogin),
                                  child: Text(_isLogin ? 'Sign up' : 'Log in'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Photo at the top of the screen with the logo and a short headline.
class _Header extends StatelessWidget {
  const _Header({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const PhotoBackground(
            image: 'assets/images/splash.jpg',
            darken: [0.25, 0.2, 0.7],
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 36),
                      const SizedBox(width: 10),
                      Text(
                        'Tour Guide',
                        style: TextStyle(
                          color: Colors.white.withAlpha(235),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'Your journey\nbegins here',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Historic sites, beaches and hidden gems in one app.',
                    style: TextStyle(color: AppColors.accent.withAlpha(235), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
