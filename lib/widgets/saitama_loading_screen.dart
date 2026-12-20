import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Full-screen loading state shown while the app initializes.
///
/// Renders [SaitamaSprite] (an animated sprite-sheet of `saitama-loading.webp`)
/// over the app's background, so the launch wait feels alive instead of a blank
/// or frozen frame.
class SaitamaLoadingScreen extends StatelessWidget {
  const SaitamaLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _SaitamaLoadingBody(),
    );
  }
}

class _SaitamaLoadingBody extends StatelessWidget {
  const _SaitamaLoadingBody();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 200,
              height: 180,
              child: SaitamaSprite(),
            ),
            const SizedBox(height: 20),
            Text(
              'Memuat…',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A looping sprite animation backed by `assets/images/icon/saitama-loading.webp`.
///
/// The asset is a 4×2 grid of frames (1344×756). Each frame is drawn with a
/// shared vertical scale and bottom-center alignment so the character stays
/// grounded while its pose changes between frames.
class SaitamaSprite extends StatefulWidget {
  const SaitamaSprite({
    super.key,
    this.frameDuration = const Duration(milliseconds: 100),
  });

  /// How long each sprite frame is shown before advancing to the next.
  final Duration frameDuration;

  @override
  State<SaitamaSprite> createState() => _SaitamaSpriteState();
}

class _SaitamaSpriteState extends State<SaitamaSprite>
    with SingleTickerProviderStateMixin {
  static const String _assetPath = 'assets/images/icon/saitama-loading.webp';
  static const int _frameCount = 8;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.frameDuration * _frameCount,
  );

  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _controller.repeat();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final stream = AssetImage(_assetPath).resolve(const ImageConfiguration());
    late final ImageStreamListener listener;
    listener = ImageStreamListener((ImageInfo info, bool synchronousCall) {
      stream.removeListener(listener);
      if (!mounted) return;
      setState(() => _image = info.image);
    });
    stream.addListener(listener);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final image = _image;
        if (image == null) return const SizedBox.shrink();
        final frame = (_controller.value * _frameCount).floor() % _frameCount;
        return CustomPaint(
          size: Size.infinite,
          painter: _SaitamaSpritePainter(image: image, frameIndex: frame),
        );
      },
    );
  }
}

class _SaitamaSpritePainter extends CustomPainter {
  _SaitamaSpritePainter({required this.image, required this.frameIndex});

  final ui.Image image;
  final int frameIndex;

  /// Source rectangles for the 8 frames laid out in a 4×2 grid.
  ///
  /// Rows span y 82–351 and y 416–685 (each 270px tall, the shared "ground"
  /// line sitting at the bottom edge). Columns are 285/284/294/295px wide
  /// because the artwork is trimmed to its content per column.
  static const List<Rect> _frames = [
    Rect.fromLTRB(31, 82, 316, 352), // row 0, frame 0
    Rect.fromLTRB(364, 82, 648, 352), // row 0, frame 1
    Rect.fromLTRB(687, 82, 981, 352), // row 0, frame 2
    Rect.fromLTRB(1018, 82, 1313, 352), // row 0, frame 3
    Rect.fromLTRB(31, 416, 316, 686), // row 1, frame 4
    Rect.fromLTRB(364, 416, 648, 686), // row 1, frame 5
    Rect.fromLTRB(687, 416, 981, 686), // row 1, frame 6
    Rect.fromLTRB(1018, 416, 1313, 686), // row 1, frame 7
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final src = _frames[frameIndex];
    // All frames share the same source height, so a single vertical scale keeps
    // the character a consistent size. Bottom-align the cell to the box so the
    // feet stay on the ground while the pose (and any jump) moves the body.
    final scale = size.height / src.height;
    final dstWidth = src.width * scale;
    final dst = Rect.fromLTWH(
      (size.width - dstWidth) / 2,
      0,
      dstWidth,
      size.height,
    );
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(covariant _SaitamaSpritePainter oldDelegate) =>
      oldDelegate.frameIndex != frameIndex || oldDelegate.image != image;
}
