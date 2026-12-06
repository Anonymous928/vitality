import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';

/// Features that have a place in the app but aren't built yet. Each one
/// opens [ComingSoonScreen] at `/coming-soon/<name>` (Chat Room is a tab, so
/// it renders [ComingSoonView] inside the shell instead).
enum UpcomingFeature {
  chatRoom(
    'Chat Room',
    Icons.chat_bubble_outline,
    'A safe, private place to talk with people who understand.',
  ),
  mindCoping(
    'Mind & coping',
    Icons.self_improvement,
    'Gentle ways to look after yourself on hard days.',
  ),
  partnerSpace(
    'Partner space',
    Icons.favorite_outline,
    'Simple words to help someone close to you understand.',
  ),
  findCare(
    'Find care',
    Icons.local_hospital_outlined,
    'Which specialist to see, and what to ask them.',
  );

  const UpcomingFeature(this.title, this.icon, this.description);
  final String title;
  final IconData icon;
  final String description;

  String get location => '/coming-soon/$name';
}

/// Full-page wrapper for features opened from a list (e.g. Learn).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.feature});
  final UpcomingFeature feature;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(feature.title)),
      body: ComingSoonView(
        featureTitle: feature.title,
        description: feature.description,
        icon: feature.icon,
      ),
    );
  }
}

/// Shared "not built yet" body: icon, badge, headline, short message and a
/// way back. Sits inside whatever app bar the caller already has.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({
    super.key,
    required this.featureTitle,
    required this.description,
    this.icon = Icons.hourglass_empty_rounded,
    this.onBack,
  });

  final String featureTitle;
  final String description;
  final IconData icon;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandColors.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: brand.activePill,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 40, color: brand.accent),
                ),
              ),
              const SizedBox(height: 24),
              const ComingSoonBadge(),
              const SizedBox(height: 12),
              Text(
                '$featureTitle is on its way',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "We're carefully building this space for you. "
                'Check back soon.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed:
                    onBack ??
                    () =>
                        context.canPop() ? context.pop() : context.go('/learn'),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small pill marking something as not available yet.
class ComingSoonBadge extends StatelessWidget {
  const ComingSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = BrandColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: brand.activePill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          'Coming soon',
          maxLines: 1,
          softWrap: false,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: brand.accent,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
