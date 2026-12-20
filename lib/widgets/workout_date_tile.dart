import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A tappable date row used to pick the scheduled day for a workout.
class WorkoutDateTile extends StatelessWidget {
  final String dateLabel;
  final VoidCallback onTap;

  const WorkoutDateTile({
    super.key,
    required this.dateLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const FaIcon(
          FontAwesomeIcons.calendarDay,
          color: AppColors.primary,
        ),
        title: Text(dateLabel),
        trailing: const FaIcon(
          FontAwesomeIcons.chevronRight,
          color: AppColors.textMuted,
        ),
        onTap: onTap,
      ),
    );
  }
}
