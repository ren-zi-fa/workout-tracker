import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Semantic category for an app notification banner.
enum AppNotificationType { info, success, warning, error }

/// A themed, non-intrusive notification banner that slides in from the top of
/// the screen, above any modal dialogs, and dismisses itself.
///
/// Use [AppNotification.show] instead of a bottom [SnackBar] for consistent,
/// theme-aware feedback (icon + color per semantic type).
class AppNotification {
  AppNotification._();

  /// Shows a top banner. Returns a future that completes once it is dismissed.
  static Future<void> show(
    BuildContext context,
    String message, {
    AppNotificationType type = AppNotificationType.info,
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return Future.value();
    return showOverlay(overlay, message, type: type, duration: duration);
  }

  /// Shows a top banner on a pre-captured [overlay] (safe to use after an
  /// async gap, when a [BuildContext] may no longer be valid).
  static Future<void> showOverlay(
    OverlayState overlay,
    String message, {
    AppNotificationType type = AppNotificationType.info,
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    final completer = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopBanner(
        message: message,
        type: type,
        duration: duration,
        onDismissed: () {
          if (entry.mounted) entry.remove();
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );
    overlay.insert(entry);
    return completer.future;
  }
}

/// Resolves the visual style for a semantic type.
({Color background, Color foreground, IconData icon}) _styleFor(
  AppNotificationType type,
) {
  switch (type) {
    case AppNotificationType.success:
      return (
        background: AppColors.success,
        foreground: Colors.white,
        icon: Icons.check_circle_outline,
      );
    case AppNotificationType.warning:
      return (
        background: AppColors.warning,
        foreground: Colors.white,
        icon: Icons.warning_amber_rounded,
      );
    case AppNotificationType.error:
      return (
        background: AppColors.error,
        foreground: Colors.white,
        icon: Icons.error_outline,
      );
    case AppNotificationType.info:
      return (
        background: AppColors.secondary,
        foreground: Colors.white,
        icon: Icons.info_outline,
      );
  }
}

class _TopBanner extends StatefulWidget {
  const _TopBanner({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final AppNotificationType type;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_TopBanner> createState() => _TopBannerState();
}

class _TopBannerState extends State<_TopBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 220),
  );

  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, -1.4),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    _controller.reverse().whenComplete(widget.onDismissed);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(widget.type);
    return IgnorePointer(
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SlideTransition(
              position: _offset,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Material(
                  color: style.background,
                  elevation: 6,
                  shadowColor: Colors.black.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(style.icon, color: style.foreground, size: 22),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            widget.message,
                            style: TextStyle(
                              color: style.foreground,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
