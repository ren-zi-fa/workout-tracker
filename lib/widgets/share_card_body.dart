part of 'share_card.dart';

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
        padding: const EdgeInsets.symmetric(vertical: 8),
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 1),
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
    final rows = _chunk(visibleItems, 2);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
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
            for (var r = 0; r < rows.length; r++) ...[
              Row(
                children: [
                  for (final item in rows[r])
                    Expanded(child: _WorkoutTile(item: item)),
                  if (rows[r].length == 1) const Expanded(child: SizedBox()),
                ],
              ),
              if (r < rows.length - 1 || hiddenCount > 0)
                const SizedBox(height: 6),
            ],
            if (hiddenCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '+$hiddenCount lainnya',
                  textAlign: TextAlign.center,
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

/// Splits [source] into chunks of at most [size] elements, keeping the order.
List<List<T>> _chunk<T>(List<T> source, int size) {
  final chunks = <List<T>>[];
  for (var i = 0; i < source.length; i += size) {
    chunks.add(
      source.sublist(i, i + size > source.length ? source.length : i + size),
    );
  }
  return chunks;
}

/// A compact workout tile sized for a two-column grid: a small illustration,
/// the exercise name and its target, plus a completion marker.
class _WorkoutTile extends StatelessWidget {
  final TodayWorkoutItem item;

  const _WorkoutTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: item.completed ? AppColors.greenSoft : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.completed ? AppColors.greenLight : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.greenSoft, AppColors.greenMist],
              ),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: AppColors.greenLight),
            ),
            child: ExerciseIllustration(asset: item.asset, size: 15),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  item.targetLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 3),
          FaIcon(
            item.completed
                ? FontAwesomeIcons.solidCircleCheck
                : FontAwesomeIcons.circle,
            size: 11,
            color: item.completed ? AppColors.greenDeep : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
