import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../data/wiki_repository.dart';

/// "From Wikipedia" part of Place details: loads the article summary with Dio.
/// Shows nothing if Wikipedia has no article or there is no internet.
class WikiSection extends StatefulWidget {
  const WikiSection({super.key, required this.placeName});

  final String placeName;

  @override
  State<WikiSection> createState() => _WikiSectionState();
}

class _WikiSectionState extends State<WikiSection> {
  late final Future<WikiSummary?> _summary;

  @override
  void initState() {
    super.initState();
    _summary = context.read<WikiRepository>().getSummary(widget.placeName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;

    return FutureBuilder<WikiSummary?>(
      future: _summary,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Row(
              children: [
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Text('Loading from Wikipedia...', style: theme.textTheme.bodySmall),
              ],
            ),
          );
        }
        final wiki = snapshot.data;
        if (wiki == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBackground : AppColors.chip,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        'W',
                        style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.w700, color: highlight),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text('From Wikipedia', style: theme.textTheme.titleMedium)),
                  ],
                ),
                const SizedBox(height: 12),
                if (wiki.imageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        wiki.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: theme.dividerColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(wiki.extract, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => launchUrl(Uri.parse(wiki.pageUrl), mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Read the full article'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
