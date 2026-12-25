import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Toggle between the predefined exercise libraries (body weight, gym,
/// recovery) and a custom exercise.
class WorkoutModeSelector extends StatelessWidget {
  final int mode;
  final void Function(int mode) onChanged;

  const WorkoutModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: 0,
            label: Text('Body Weight'),
            icon: FaIcon(FontAwesomeIcons.person),
          ),
          ButtonSegment(
            value: 1,
            label: Text('Gym'),
            icon: FaIcon(FontAwesomeIcons.dumbbell),
          ),
          ButtonSegment(
            value: 2,
            label: Text('Recovery'),
            icon: FaIcon(FontAwesomeIcons.heartPulse),
          ),
          ButtonSegment(
            value: 3,
            label: Text('Kustom'),
            icon: FaIcon(FontAwesomeIcons.circlePlus),
          ),
        ],
        selected: {mode},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
