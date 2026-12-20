part of 'contribution_heatmap.dart';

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
