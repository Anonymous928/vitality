import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../coming_soon/coming_soon.dart';

/// Content hub (Clue pattern). Sections fill in as content is written.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _Section(
          icon: Icons.fact_check_outlined,
          title: 'Self-check',
          subtitle: 'See how your symptoms compare to POIS',
          onTap: () => context.push('/self-check'),
        ),
        _Section(
          icon: Icons.science_outlined,
          title: 'Evidence library',
          subtitle: 'What research says about each treatment',
          onTap: () => context.push('/evidence'),
        ),
        const _Section.comingSoon(
          UpcomingFeature.mindCoping,
          subtitle: 'Coping tips and self-care for hard days',
        ),
        const _Section.comingSoon(
          UpcomingFeature.partnerSpace,
          subtitle: 'Help someone close to you understand POIS',
        ),
        const _Section.comingSoon(
          UpcomingFeature.findCare,
          subtitle: 'Which specialist to see and what to ask',
        ),
        _Section(
          icon: Icons.forum_outlined,
          title: 'Community',
          subtitle: 'Connect with others on r/POIS and POISCenter',
          onTap: () => context.push('/community'),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required VoidCallback this.onTap,
  }) : upcoming = null;

  /// Tappable like the others, but opens the coming-soon page and shows a
  /// badge where the chevron would be.
  const _Section.comingSoon(
    UpcomingFeature this.upcoming, {
    required this.subtitle,
  }) : icon = null,
       title = null,
       onTap = null;

  final IconData? icon;
  final String? title;
  final String subtitle;
  final VoidCallback? onTap;
  final UpcomingFeature? upcoming;

  @override
  Widget build(BuildContext context) {
    final soon = upcoming;
    return ListTile(
      leading: Icon(soon?.icon ?? icon),
      title: Text(soon?.title ?? title!),
      subtitle: Text(subtitle),
      trailing: soon == null
          ? const Icon(Icons.chevron_right)
          : const ComingSoonBadge(),
      onTap: soon == null ? onTap : () => context.push(soon.location),
    );
  }
}
