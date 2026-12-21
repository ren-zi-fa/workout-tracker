import 'package:material_ui/material_ui.dart';

import 'feature_tour_keys.dart';
import 'feature_tour_step.dart';

/// The ordered list of steps for the first-time feature tour.
///
/// Kept as a single source of truth so both the tour controller (ordering,
/// navigation) and the [Showcase] wrappers (title/description) read the same
/// copy and target metadata.
class FeatureTourSteps {
  FeatureTourSteps._();

  static const _rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );

  static final List<FeatureTourStep> all = [
    FeatureTourStep(
      key: FeatureTourKeys.homeFab,
      title: 'Latihan Baru',
      description:
          'Ketuk tombol + untuk menambahkan latihan baru. Pilih dari '
          'perpustakaan, atau buat latihan costum Anda sendiri.',
      tabIndex: 0,
      targetShape: const CircleBorder(),
    ),
    FeatureTourStep(
      key: FeatureTourKeys.homeSection,
      title: 'Pengingat',
      description:
          'Setelah latihan terjadwal, ketuk "Atur pengingat" di bawah kartu '
          'latihan untuk menerima notifikasi harian.',
      tabIndex: 0,
      targetShape: _rounded,
      enableAutoScroll: true,
    ),
    FeatureTourStep(
      key: FeatureTourKeys.scheduleDayStrip,
      title: 'Pilih Hari',
      description:
          'Pilih hari untuk melihat dan mengelola latihan pada tanggal '
          'tersebut. Tombol + juga tersedia untuk menambah jadwal.',
      tabIndex: 1,
      targetShape: _rounded,
    ),
    FeatureTourStep(
      key: FeatureTourKeys.profileStats,
      title: 'Statistik',
      description:
          'Pantau latihan tercatat, jumlah selesai, streak harian, dan total '
          'jarak Anda di sini.',
      tabIndex: 2,
      targetShape: _rounded,
      enableAutoScroll: true,
    ),
    FeatureTourStep(
      key: FeatureTourKeys.profileAudio,
      title: 'Atur Suara',
      description:
          'Nyalakan atau matikan musik latar dan efek suara, lalu sesuaikan '
          'volumenya sesuai keinginan.',
      tabIndex: 2,
      targetShape: _rounded,
      enableAutoScroll: true,
    ),
    FeatureTourStep(
      key: FeatureTourKeys.profileBackup,
      title: 'Simpan Data',
      description:
          'Simpan semua data Anda ke file cadangan, atau pulihkan dari '
          'cadangan kapan saja.',
      tabIndex: 2,
      targetShape: _rounded,
      enableAutoScroll: true,
    ),
  ];

  /// The ordered list of target keys, ready for `startShowCase`.
  static List<GlobalKey> get keys =>
      all.map((step) => step.key).toList(growable: false);

  /// Looks up a step by its target [key], or null when [key] is not part of
  /// the tour.
  static FeatureTourStep? byKey(GlobalKey key) {
    for (final step in all) {
      if (step.key == key) return step;
    }
    return null;
  }
}
