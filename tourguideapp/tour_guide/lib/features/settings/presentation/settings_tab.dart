import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/settings_repository.dart';
import '../logic/settings_cubit.dart';

/// Screen 8 (Settings tab): dark mode, notifications, interests and log out.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to use the app.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.auth, (_) => false);
  }

  /// Fills a new Firebase project with the sample data (debug builds only).
  Future<void> _uploadSampleData(BuildContext context) async {
    final uploader = context.read<AppRepositories>().sampleData;
    if (uploader == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Uploading sample data... (about 1-2 minutes)'), duration: Duration(minutes: 3)));
    try {
      final count = await uploader.upload();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Done: $count items uploaded to Firestore.')));
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canUploadSamples = kDebugMode && context.read<AppRepositories>().sampleData != null;
    final isDark = theme.brightness == Brightness.dark;
    final email = context.read<AuthCubit>().currentUser?.email ?? '';
    final name = Formatters.firstNameFromEmail(email);

    return SafeArea(
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            children: [
              Text('Settings', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 20),
              _Section(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.accent,
                          child: Text(
                            name[0],
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: theme.textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(email, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle('Preferences'),
              _Section(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark mode'),
                    value: settings.darkMode,
                    onChanged: cubit.setDarkMode,
                  ),
                  const _Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_none_rounded),
                    title: const Text('Notifications'),
                    value: settings.notifications,
                    onChanged: cubit.setNotifications,
                  ),
                  const _Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.near_me_outlined),
                    title: const Text('Nearby alerts'),
                    subtitle: const Text("Notify me when I'm near a place"),
                    value: settings.nearbyAlerts,
                    onChanged: (value) async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await cubit.setNearbyAlerts(value);
                      if (!ok) {
                        messenger
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(
                            content: Text('Turn on location and allow Tour Guide to use it.'),
                          ));
                      }
                    },
                  ),
                  const _Divider(),
                  ListTile(
                    leading: const Icon(Icons.tune_rounded),
                    title: const Text('Edit interests'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.interests, arguments: true),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle('Account'),
              _Section(
                children: [
                  ListTile(
                    leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                    title: Text(
                      'Log out',
                      style: TextStyle(
                        color: isDark ? const Color(0xFFE5807A) : AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _logout(context),
                  ),
                ],
              ),
              // Only in debug builds: the team uses it once to fill Firestore.
              if (canUploadSamples) ...[
                const SizedBox(height: 24),
                _SectionTitle('Developer'),
                _Section(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud_upload_outlined),
                      title: const Text('Upload sample data'),
                      subtitle: const Text('Places of 34 countries, companies, hotels and reviews to Firestore'),
                      onTap: () => _uploadSampleData(context),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(text.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const Divider(height: 1, indent: 56);
}
