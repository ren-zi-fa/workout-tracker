import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A labelled volume slider used for background music and sound effects.
class VolumeSlider extends StatelessWidget {
  final FaIconData icon;
  final Color color;
  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;

  const VolumeSlider({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          FaIcon(icon, size: 18, color: enabled ? color : AppColors.textMuted),
          Expanded(
            child: Slider(
              value: value,
              onChanged: enabled ? onChanged : null,
              min: 0,
              max: 1,
              divisions: 20,
              label: '${(value * 100).round()}%',
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
