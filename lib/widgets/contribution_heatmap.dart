import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// GitHub-style contribution heatmap showing the last [months] months.
///
/// Each cell is one day. Activity level 0 = no activity (dark), higher levels
/// get progressively brighter green. Tapping a cell shows that day's summary.
class ContributionHeatmap extends StatelessWidget {
  final Map<DateTime, int> activityByDay;
  final int months;
  final DateTime? today;

  const ContributionHeatmap({
    super.key,
    required this.activityByDay,
    this.months = 12,
    this.today,
  });

  static const double _cell = 12.0;
  static const double _gap = 3.0;
  static const double _stride = _cell + _gap;
  static const double _labelHeight = 18.0;

  @override
  Widget build(BuildContext context) {
    final now = normalizeDay(today ?? DateTime.now());
    final startMonth = DateTime(now.year, now.month - (months - 1), 1);
    // Align the grid to start on a Sunday.
    final start = startMonth.subtract(Duration(days: startMonth.weekday % 7));
    // End on the Saturday of the current week.
    final end = now.add(Duration(days: 6 - (now.weekday % 7)));
    final totalDays = end.difference(start).inDays + 1;
    final columns = (totalDays / 7).ceil();

    // grid[column][row], null = future day.
    final grid = List.generate(
      columns,
      (c) => List<DateTime?>.generate(7, (r) {
        final day = start.add(Duration(days: c * 7 + r));
        return day.isAfter(now) ? null : day;
      }),
    );

    final monthLabels = <(int, String)>[];
    int? lastMonth;
    for (var c = 0; c < columns; c++) {
      DateTime? day;
      for (final d in grid[c]) {
        if (d != null) {
          day = d;
          break;
        }
      }
      if (day == null) break;
      if (day.month != lastMonth) {
        monthLabels.add((c, monthName(day, short: true)));
        lastMonth = day.month;
      }
    }

    var totalInRange = 0;
    activityByDay.forEach((d, v) {
      if (!d.isBefore(start) && !d.isAfter(now)) totalInRange += v;
    });

    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      // The activity card keeps the neutral border while the rest of the
      // cards use the green card outline from the app theme.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.greenSoft],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Aktivitas',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.greenDeep,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$totalInRange latihan',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.greenDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WeekdayLabels(topOffset: _labelHeight + 4),
                  const SizedBox(width: 6),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: columns * _stride,
                            height: _labelHeight,
                            child: Stack(
                              children: [
                                for (final (c, label) in monthLabels)
                                  Positioned(
                                    left: c * _stride,
                                    top: 0,
                                    child: Text(
                                      label,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: columns * _stride,
                            height: 7 * _stride,
                            child: Stack(
                              children: [
                                for (var c = 0; c < columns; c++)
                                  for (var r = 0; r < 7; r++)
                                    _buildCell(context, grid[c][r], c, r),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const _Legend(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCell(BuildContext context, DateTime? day, int c, int r) {
    final position = Positioned(
      left: c * _stride,
      top: r * _stride,
      child: SizedBox(width: _cell, height: _cell),
    );

    if (day == null) return position;

    final count = activityByDay[normalizeDay(day)] ?? 0;
    final color = AppColors.heatLevels[_level(count)];

    return Positioned(
      left: c * _stride,
      top: r * _stride,
      child: GestureDetector(
        onTap: () => _showDaySummary(context, day, count),
        child: Container(
          width: _cell,
          height: _cell,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  int _level(int count) {
    if (count <= 0) return 0;
    if (count == 1) return 1;
    if (count == 2) return 2;
    if (count == 3) return 3;
    return 4;
  }

  void _showDaySummary(BuildContext context, DateTime day, int count) {
    final label = count == 0 ? 'Tidak ada aktivitas' : '$count latihan selesai';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                formatDayFull(day),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeekdayLabels extends StatelessWidget {
  final double topOffset;

  const _WeekdayLabels({required this.topOffset});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w600);
    const labels = {1: 'Sen', 3: 'Rab', 5: 'Jum'};
    return SizedBox(
      width: 26,
      child: Column(
        children: [
          SizedBox(height: topOffset),
          for (var r = 0; r < 7; r++)
            SizedBox(
              height: ContributionHeatmap._stride,
              child: labels[r] == null
                  ? const SizedBox.shrink()
                  : Text(labels[r]!, style: style),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: AppColors.textMuted);
    return Row(
      children: [
        Text('Kurang', style: style),
        const SizedBox(width: 6),
        for (final color in AppColors.heatLevels)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 6),
        Text('Lebih', style: style),
      ],
    );
  }
}
