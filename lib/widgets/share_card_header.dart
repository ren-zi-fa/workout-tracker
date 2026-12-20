part of 'share_card.dart';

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
