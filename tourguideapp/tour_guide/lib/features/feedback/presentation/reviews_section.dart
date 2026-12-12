import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/review.dart';
import '../logic/feedback_cubit.dart';

/// "Reviews" part of Place details: average stars, the reviews, and a
/// button to write one.
class ReviewsSection extends StatefulWidget {
  const ReviewsSection({super.key, required this.placeId});

  final String placeId;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  @override
  void initState() {
    super.initState();
    context.read<FeedbackCubit>().load(widget.placeId);
  }

  Future<void> _writeReview() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: context.read<FeedbackCubit>(),
        child: _ReviewSheet(
          placeId: widget.placeId,
          author: Formatters.firstNameFromEmail(context.read<AuthCubit>().currentUser?.email),
        ),
      ),
    );
    if (added == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Thanks! Your review was added.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final feedback = context.select<FeedbackCubit, FeedbackState>((c) => c.state);
    final reviews = feedback.reviewsOf(widget.placeId);
    final error = feedback.errorOf(widget.placeId);
    final isLoading = feedback.isLoading(widget.placeId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Reviews', style: theme.textTheme.titleLarge)),
            TextButton.icon(
              onPressed: _writeReview,
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: const Text('Write a review'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // A failed load says so, with a way to try again, instead of spinning.
        if (error != null && reviews == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(error, style: theme.textTheme.bodySmall),
                TextButton(
                  onPressed: () => context.read<FeedbackCubit>().load(widget.placeId),
                  child: const Text('Try again'),
                ),
              ],
            ),
          )
        else if (reviews == null || isLoading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (reviews.isEmpty)
          Text('No reviews yet. Be the first to share your visit.', style: theme.textTheme.bodySmall)
        else ...[
          Row(
            children: [
              Text(
                averageStars(reviews).toStringAsFixed(1),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StarsRow(stars: averageStars(reviews).round()),
                  const SizedBox(height: 2),
                  Text(
                    '${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final review in reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReviewTile(review: review),
            ),
        ],
      ],
    );
  }
}

/// Five stars, the first [stars] filled.
class StarsRow extends StatelessWidget {
  const StarsRow({super.key, required this.stars, this.size = 16});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: AppColors.accent,
          ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final date = '${review.date.day} ${_months[review.date.month - 1]} ${review.date.year}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: isDark ? AppColors.accent : AppColors.primary,
                child: Text(
                  review.author.isEmpty ? '?' : review.author[0].toUpperCase(),
                  style: TextStyle(
                    color: isDark ? AppColors.primary : Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.author, style: theme.textTheme.titleMedium?.copyWith(fontSize: 14)),
                    Text(date, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
                  ],
                ),
              ),
              StarsRow(stars: review.stars, size: 14),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review.comment, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet: pick stars, write a comment, submit.
class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.placeId, required this.author});

  final String placeId;
  final String author;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final saved = await context.read<FeedbackCubit>().add(Review(
          placeId: widget.placeId,
          author: widget.author,
          stars: _stars,
          comment: _comment.text.trim(),
          date: DateTime.now(),
        ));
    if (!mounted) return;
    if (!saved) {
      // Keep the sheet open with the text the user typed, and say what happened.
      setState(() {
        _sending = false;
        _error = 'Could not save your review. Check your connection and try again.';
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const labels = ['Tap a star to rate', 'Poor', 'Fair', 'Good', 'Very good', 'Excellent'];

    return Padding(
      // Moves the sheet above the keyboard.
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How was your visit?', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _stars = i),
                  icon: Icon(
                    i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 38,
                    color: AppColors.accent,
                  ),
                ),
            ],
          ),
          Center(child: Text(labels[_stars], style: theme.textTheme.bodySmall)),
          const SizedBox(height: 16),
          TextField(
            controller: _comment,
            maxLines: 3,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Tell other travelers what you liked (optional)'),
          ),
          if (_error != null) ...[
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _stars == 0 || _sending ? null : _submit,
              child: _sending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Submit review'),
            ),
          ),
        ],
      ),
    );
  }
}
