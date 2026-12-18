import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an exercise illustration from its SVG asset.
///
/// When [animate] is true and a second pose exists, the two poses are cycled
/// with a subtle cross-fade to convey movement.
class ExerciseIllustration extends StatefulWidget {
  final String asset;
  final double size;
  final bool animate;

  const ExerciseIllustration({
    super.key,
    required this.asset,
    this.size = 72,
    this.animate = false,
  });

  @override
  State<ExerciseIllustration> createState() => _ExerciseIllustrationState();
}

class _ExerciseIllustrationState extends State<ExerciseIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  String get _path1 => 'assets/images/exercises/${widget.asset}.svg';
  String get _path2 => 'assets/images/exercises/${widget.asset}_2.svg';

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant ExerciseIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) {
      return SvgPicture.asset(_path1, width: widget.size, height: widget.size);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final phase = _controller.value < 0.5 ? 0 : 1;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: SvgPicture.asset(
            phase == 0 ? _path1 : _path2,
            key: ValueKey<int>(phase),
            width: widget.size,
            height: widget.size,
          ),
        );
      },
    );
  }
}
