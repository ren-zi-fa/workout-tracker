import 'package:material_ui/material_ui.dart';

/// Global keys used to identify the widgets highlighted by the feature tour.
///
/// Each key is attached to a [Showcase] widget in the screen that renders the
/// target, so the tour can locate it regardless of where it sits in the tree.
class FeatureTourKeys {
  FeatureTourKeys._();

  /// Home — the floating action button used to add a workout.
  static final GlobalKey homeFab = GlobalKey(
    debugLabel: 'feature_tour.homeFab',
  );

  /// Home — the "Latihan Hari Ini" section header (anchor for the reminder tip).
  static final GlobalKey homeSection = GlobalKey(
    debugLabel: 'feature_tour.homeSection',
  );

  /// Jadwal — the horizontal day picker strip.
  static final GlobalKey scheduleDayStrip = GlobalKey(
    debugLabel: 'feature_tour.scheduleDayStrip',
  );

  /// Profil — the statistics grid.
  static final GlobalKey profileStats = GlobalKey(
    debugLabel: 'feature_tour.profileStats',
  );

  /// Profil — the music & sound settings card.
  static final GlobalKey profileAudio = GlobalKey(
    debugLabel: 'feature_tour.profileAudio',
  );

  /// Profil — the backup/restore data card.
  static final GlobalKey profileBackup = GlobalKey(
    debugLabel: 'feature_tour.profileBackup',
  );
}
