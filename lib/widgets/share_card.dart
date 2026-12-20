import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/today_summary.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'exercise_illustration.dart';

/// A static 9:16 (360×640 logical) card that summarizes today's workouts.
///
/// Wrapped in a [RepaintBoundary] so it can be rasterized to PNG for sharing.
/// Rendered at 3x pixel ratio elsewhere, producing a 1080×1920 image.
class WorkoutShareCard extends StatelessWidget {
  final TodaySummary summary;
  final GlobalKey boundaryKey;

  const WorkoutShareCard({
    super.key,
    required this.summary,
    required this.boundaryKey,
  });

  static const double _width = 360;
  static const double _height = 640;

  /// Maximum number of individual workout rows rendered on the card; any
  /// remainder is collapsed into a "+N lainnya" line.
  static const int _maxRows = 4;

  @override
  Widget build(BuildContext context) {
    final visibleItems = summary.items.take(_maxRows).toList();
    final hiddenCount = summary.items.length - visibleItems.length;

    return RepaintBoundary(
      key: boundaryKey,
      child: Container(
        width: _width,
        height: _height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.greenDeep, AppColors.green, AppColors.teal],
            stops: [0.0, 0.62, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
            Positioned(
              top: 70,
              right: -36,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greenLight.withValues(alpha: 0.22),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(date: summary.date),
                  const SizedBox(height: 18),
                  _Hero(summary: summary),
                  const SizedBox(height: 16),
                  _Stats(summary: summary),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _DetailCard(
                      summary: summary,
                      visibleItems: visibleItems,
                      hiddenCount: hiddenCount,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Footer(profileName: summary.profileName),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DateTime date;

  const _Header({required this.date});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.32)),
          ),
          child: const FaIcon(
            FontAwesomeIcons.dumbbell,
            color: Colors.white,
            size: 14,
          ),
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Text(
            'MyWorkout',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Text(
            formatDayFull(date),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  final TodaySummary summary;

  const _Hero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final done = summary.hasCompleted;
    final pillForeground = done ? AppColors.greenDeep : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: done ? Colors.white : Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(20),
            border: done
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                done ? FontAwesomeIcons.check : FontAwesomeIcons.clock,
                size: 11,
                color: pillForeground,
              ),
              const SizedBox(width: 5),
              Text(
                done ? 'Latihan Selesai' : 'Belum selesai',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: pillForeground,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        const Text(
          'Latihan Hari Ini',
          style: TextStyle(
            color: Colors.white,
            fontSize: 33,
            fontWeight: FontWeight.w900,
            height: 1.06,
            letterSpacing: -0.7,
            shadows: [
              Shadow(
                color: Color(0x33000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${weekdayName(summary.date)}, ${formatDayFull(summary.date)}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  final TodaySummary summary;

  const _Stats({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatTile(value: '${summary.totalCount}', label: 'Latihan'),
        const SizedBox(width: 10),
        _StatTile(value: '${summary.completedCount}', label: 'Selesai'),
        const SizedBox(width: 10),
        _StatTile(value: '${summary.streak}', label: 'Streak'),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.84),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final TodaySummary summary;
  final List<TodayWorkoutItem> visibleItems;
  final int hiddenCount;

  const _DetailCard({
    required this.summary,
    required this.visibleItems,
    required this.hiddenCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Flexible(
                      child: Text(
                        'DETAIL LATIHAN',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.greenDeep,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.greenLight),
                ),
                child: Text(
                  '${summary.completedCount}/${summary.totalCount} selesai',
                  style: const TextStyle(
                    color: AppColors.greenDeep,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (visibleItems.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Belum ada latihan hari ini',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else ...[
            for (final item in visibleItems) ...[
              _WorkoutRow(item: item),
              if (item != visibleItems.last || hiddenCount > 0)
                const SizedBox(height: 5),
            ],
            if (hiddenCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '+$hiddenCount lainnya',
                  style: const TextStyle(
                    color: AppColors.greenDeep,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _WorkoutRow extends StatelessWidget {
  final TodayWorkoutItem item;

  const _WorkoutRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: item.completed ? AppColors.greenSoft : AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.completed ? AppColors.greenLight : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.greenSoft, AppColors.greenMist],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.greenLight),
            ),
            child: ExerciseIllustration(asset: item.asset, size: 26),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.valueLabel} · target ${item.targetLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: item.completed
                  ? AppColors.green.withValues(alpha: 0.16)
                  : AppColors.surfaceAlt,
            ),
            child: FaIcon(
              item.completed
                  ? FontAwesomeIcons.solidCircleCheck
                  : FontAwesomeIcons.circle,
              size: item.completed ? 14 : 12,
              color: item.completed ? AppColors.greenDeep : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final String profileName;

  const _Footer({required this.profileName});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Konsisten adalah kunci 💪',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'oleh $profileName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
