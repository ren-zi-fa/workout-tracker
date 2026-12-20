part of 'workout_detail_screen.dart';

/// The large illustration card shown at the top of the detail screen.
class _HeroCard extends StatelessWidget {
  final Exercise exercise;

  const _HeroCard({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.greenSoft],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.cardBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -36,
            right: -28,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.green.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -42,
            left: -32,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal.withValues(alpha: 0.10),
              ),
            ),
          ),
          Center(
            child: ExerciseIllustration(
              asset: exercise.asset,
              size: 150,
              animate: exercise.hasMovement,
            ),
          ),
        ],
      ),
    );
  }
}

/// The pill showing the workout's target below the illustration.
class _TargetPill extends StatelessWidget {
  final String targetLabel;

  const _TargetPill({required this.targetLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.greenLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FaIcon(
            FontAwesomeIcons.bullseye,
            size: 14,
            color: AppColors.greenDeep,
          ),
          const SizedBox(width: 7),
          Text(
            'Target: $targetLabel',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.greenDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// The badge shown once the workout has been marked complete.
class _CompletedBadge extends StatelessWidget {
  const _CompletedBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.greenMist,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.greenLight),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(
              FontAwesomeIcons.solidCircleCheck,
              size: 14,
              color: AppColors.greenDeep,
            ),
            SizedBox(width: 6),
            Text(
              'Selesai',
              style: TextStyle(
                color: AppColors.greenDeep,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The "save progress" and "mark complete" action row.
class _ActionButtons extends StatelessWidget {
  final bool completed;
  final bool targetReached;
  final VoidCallback onSaveProgress;
  final VoidCallback onComplete;

  const _ActionButtons({
    required this.completed,
    required this.targetReached,
    required this.onSaveProgress,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onSaveProgress,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.greenDeep,
              backgroundColor: AppColors.surface.withValues(alpha: 0.72),
              side: const BorderSide(color: AppColors.cardBorder, width: 1.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Simpan progres',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: (completed || !targetReached) ? null : onComplete,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.greenDeep,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.greenMist,
              disabledForegroundColor: AppColors.greenDeep,
              elevation: (completed || !targetReached) ? 0 : 2,
              shadowColor: AppColors.green.withValues(alpha: 0.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              completed ? 'Selesai' : 'Tandai selesai',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// A round +/- stepper button for adjusting the tracked value.
class _StepButton extends StatelessWidget {
  final FaIconData icon;
  final VoidCallback? onTap;
  final bool primary;

  const _StepButton({
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: enabled
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: primary
                      ? const [AppColors.green, AppColors.greenDeep]
                      : const [AppColors.surface, AppColors.greenSoft],
                )
              : null,
          color: enabled ? null : AppColors.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(
            color: !enabled
                ? AppColors.border
                : primary
                ? AppColors.greenDeep
                : AppColors.cardBorder,
            width: 1.4,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.green.withValues(
                      alpha: primary ? 0.30 : 0.14,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: FaIcon(
          icon,
          color: !enabled
              ? AppColors.textMuted
              : primary
              ? Colors.white
              : AppColors.greenDeep,
          size: 24,
        ),
      ),
    );
  }
}
