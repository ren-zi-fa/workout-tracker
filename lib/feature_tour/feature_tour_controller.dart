import 'package:material_ui/material_ui.dart';
import 'package:showcaseview/showcaseview.dart';

import '../theme/app_colors.dart';
import 'feature_tour_step.dart';

/// Coordinates the first-time interactive feature tour built on `showcaseview`.
///
/// It owns the tour's [ShowcaseView] registration (a single, named scope) and
/// drives the only piece of state the tour needs to manage beyond the overlay
/// itself: switching the [HomeShell] tab so each target is visible before its
/// spotlight appears.
///
/// This keeps the tour logic out of the screen widgets — screens only wrap
/// their targets with a [Showcase] via `feature_tour/showcase.dart`.
class FeatureTourController {
  /// Unique scope name so the tour never clashes with other scopes.
  static const String scope = 'reptrack_feature_tour';

  final List<FeatureTourStep> steps;

  /// Switches the app shell to the given tab index.
  final void Function(int tabIndex)? onSwitchTab;

  /// Called once when the tour is either completed or dismissed.
  final Future<void> Function()? onFinished;

  bool _registered = false;

  FeatureTourController({
    required this.steps,
    this.onSwitchTab,
    this.onFinished,
  });

  /// Registers the showcase scope. Must run before any [Showcase] widget is
  /// built (i.e. in `initState` of the widget that hosts the targets).
  void register() {
    if (_registered) return;
    _registered = true;

    ShowcaseView.register(
      scope: scope,
      onStart: _onStart,
      onFinish: _handleFinished,
      onDismiss: (_) => _handleFinished(),
      blurValue: 0,
      overlayColor: AppColors.secondary,
      overlayOpacity: 0.78,
      // The default tooltip "bounce" is an infinite animation that never
      // settles; a static spotlight is also calmer and less distracting.
      disableMovingAnimation: true,
    );
  }

  /// Starts the tour if it hasn't been completed/skipped yet. Call this after
  /// the first frame so every target has been laid out.
  void start() {
    if (!_registered) register();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowcaseView.getNamed(scope)
          .startShowCase(steps.map((step) => step.key).toList(growable: false));
    });
  }

  /// Releases the tour's global registration when the host is disposed.
  void unregister() {
    if (!_registered) return;
    _registered = false;
    ShowcaseView.getNamed(scope).unregister();
  }

  void _onStart(int? index, GlobalKey key) {
    if (index == null || index < 0 || index >= steps.length) return;
    final tabIndex = steps[index].tabIndex;
    onSwitchTab?.call(tabIndex);
  }

  Future<void> _handleFinished() async {
    await onFinished?.call();
  }
}
