import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import 'stat_card.dart';

/// The 2×2 (or 4×1 on wide layouts) statistics grid shown on the profile.
class ProfileStatGrid extends StatelessWidget {
  final WorkoutRepository repo;

  const ProfileStatGrid({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adapt the number of columns to the available width so the cards (and
        // their labels) never get squeezed or truncated.
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final cards = <StatCard>[
          StatCard(
            label: 'Latihan tercatat',
            value: '${repo.loggedCount}',
            icon: FontAwesomeIcons.dumbbell,
            color: AppColors.primary,
          ),
          StatCard(
            label: 'Selesai',
            value: '${repo.completedCount}',
            icon: FontAwesomeIcons.circleCheck,
            color: AppColors.success,
          ),
          StatCard(
            label: 'Streak hari',
            value: '${repo.currentStreak()} hari',
            icon: FontAwesomeIcons.fire,
            color: AppColors.accent,
          ),
          StatCard(
            label: 'Total jarak',
            value: '${repo.totalDistanceKm} km',
            icon: FontAwesomeIcons.road,
            color: AppColors.info,
          ),
        ];
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards)
              SizedBox(width: cardWidth, height: 92, child: card),
          ],
        );
      },
    );
  }
}
