import 'package:material_ui/material_ui.dart';

/// A single step in the first-time interactive feature tour.
///
/// Each step describes a target widget (identified by [key]) and the copy
/// shown in its coach mark, together with the app shell tab it lives on so the
/// tour can switch tabs before the spotlight appears.
class FeatureTourStep {
  /// Identifies the [Showcase] widget that wraps the target on screen.
  final GlobalKey key;

  /// Short title shown in the coach mark.
  final String title;

  /// Easy-to-understand description shown under [title].
  final String description;

  /// The [HomeShell] tab index this target lives on (0 = Beranda, 1 = Jadwal,
  /// 2 = Profil).
  final int tabIndex;

  /// Shape of the highlight drawn around the target.
  final ShapeBorder targetShape;

  /// Whether to auto-scroll the target into view before highlighting it. Only
  /// enable this for targets that live inside a scrollable (ListViews).
  final bool enableAutoScroll;

  const FeatureTourStep({
    required this.key,
    required this.title,
    required this.description,
    required this.tabIndex,
    this.targetShape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    this.enableAutoScroll = false,
  });
}
