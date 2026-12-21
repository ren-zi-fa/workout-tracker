import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../feature_tour/feature_tour_keys.dart';
import '../feature_tour/feature_tour_showcase.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/audio_settings_card.dart';
import '../widgets/avatar.dart';
import '../widgets/profile_data_actions.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/profile_stat_grid.dart';
import '../widgets/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final name = repo.profileName;
    final storageSize = repo.storageUsageBytes;
    final memberSince = repo.profileCreatedAt;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            'Profil',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _buildHeader(context, repo, name, memberSince),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Statistik Anda'),
          const SizedBox(height: 12),
          showcaseTarget(
            FeatureTourKeys.profileStats,
            ProfileStatGrid(repo: repo),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Tubuh',
            trailing: IconButton(
              onPressed: () => showEditBodyDialog(context, repo),
              icon: const FaIcon(
                FontAwesomeIcons.penToSquare,
                color: AppColors.purple,
              ),
              tooltip: 'Ubah ukuran tubuh',
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _row(
                    context,
                    'Berat Badan',
                    repo.profileWeight == null
                        ? '—'
                        : '${trimTrailingZero(repo.profileWeight!)} kg',
                  ),
                  const Divider(height: 24),
                  _row(
                    context,
                    'Tinggi Badan',
                    repo.profileHeight == null
                        ? '—'
                        : '${trimTrailingZero(repo.profileHeight!)} cm',
                  ),
                  const Divider(height: 24),
                  _row(
                    context,
                    'Lingkar Pinggang',
                    repo.profileWaist == null
                        ? '—'
                        : '${trimTrailingZero(repo.profileWaist!)} cm',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Musik & Suara'),
          const SizedBox(height: 12),
          showcaseTarget(
            FeatureTourKeys.profileAudio,
            const AudioSettingsCard(),
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Perangkat',
            subtitle: 'Penggunaan aplikasi ini di perangkat',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _row(context, 'Penyimpanan data', formatBytes(storageSize)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Cadangan Data',
            subtitle: 'Simpan atau pulihkan data Anda',
          ),
          const SizedBox(height: 12),
          showcaseTarget(
            FeatureTourKeys.profileBackup,
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.save_alt,
                      color: AppColors.textSecondary,
                    ),
                    title: const Text('Backup data'),
                    subtitle: const Text(
                      'Simpan semua data ke file terkompresi',
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                    ),
                    onTap: () => backupData(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.restore,
                      color: AppColors.textSecondary,
                    ),
                    title: const Text('Import data'),
                    subtitle: const Text('Pulihkan data dari file cadangan'),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                    ),
                    onTap: () => importData(context, repo),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Tentang'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _row(context, 'Aplikasi', 'MyWorkout'),
                  const Divider(height: 24),
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      final version = snapshot.data?.version;
                      return _row(context, 'Versi', version ?? '—');
                    },
                  ),
                  const Divider(height: 24),
                  _row(context, 'Penyimpanan', 'Hanya di perangkat'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => confirmResetAllData(context, repo),
            icon: const FaIcon(
              FontAwesomeIcons.rotate,
              color: AppColors.danger,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            label: const Text('Hapus semua data'),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Data Anda disimpan secara lokal di perangkat ini.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WorkoutRepository repo,
    String name,
    DateTime? memberSince,
  ) {
    return Row(
      children: [
        UserAvatar(name: name, radius: 36),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                memberSince == null
                    ? 'Anggota sejak hari ini'
                    : 'Anggota sejak ${formatDayFull(memberSince)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => showEditNameDialog(context, repo),
          icon: const FaIcon(
            FontAwesomeIcons.penToSquare,
            color: AppColors.blue,
          ),
          tooltip: 'Ubah nama',
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
