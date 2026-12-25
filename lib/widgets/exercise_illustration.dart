import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an exercise illustration from its asset.
///
/// Supports both vector (`.svg`) and raster (`.png`) assets. When [animate] is
/// true and a second pose exists, the two poses are cycled with a subtle
/// cross-fade to convey movement.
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

  /// Whether the asset is a raster image (`.png`) instead of a vector (`.svg`).
  bool get _isRaster => widget.asset.endsWith('.png');

  /// Base asset name without extension, used to derive the second pose.
  String get _base {
    final asset = widget.asset;
    return _isRaster ? asset.substring(0, asset.length - 4) : asset;
  }

  String get _path1 => _isRaster
      ? 'assets/images/exercises/${widget.asset}'
      : 'assets/images/exercises/${widget.asset}.svg';

  String get _path2 => _isRaster
      ? 'assets/images/exercises/${_base}_2.png'
      : 'assets/images/exercises/${widget.asset}_2.svg';

  Widget _illustration(String path, {Key? key}) {
    if (_isRaster) {
      return Image.asset(
        path,
        key: key,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      );
    }
    return SvgPicture.asset(
      path,
      key: key,
      width: widget.size,
      height: widget.size,
    );
  }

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
      return _illustration(_path1);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final phase = _controller.value < 0.5 ? 0 : 1;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _illustration(
            phase == 0 ? _path1 : _path2,
            key: ValueKey<int>(phase),
          ),
        );
      },
    );
  }
}
