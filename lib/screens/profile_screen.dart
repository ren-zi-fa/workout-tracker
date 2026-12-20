import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/backup_service.dart';
import '../services/background_music_service.dart';
import '../services/sound_service.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/avatar.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final name = repo.profileName;
    final storageSize = repo.storageUsageBytes;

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
          Row(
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
                      'Anggota sejak ${formatDayFull(DateTime.now())}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editName(context, repo),
                icon: const FaIcon(FontAwesomeIcons.penToSquare, color: AppColors.blue),
                tooltip: 'Ubah nama',
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Statistik Anda'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              // Adapt the number of columns to the available width so the
              // cards (and their labels) never get squeezed or truncated.
              final columns = constraints.maxWidth >= 520 ? 4 : 2;
              const spacing = 12.0;
              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              final cards = <StatCard>[
                StatCard(
                  label: 'Latihan tercatat',
                  value: '${repo.loggedCount}',
                  icon: FontAwesomeIcons.dumbbell,
                  color: AppColors.primary,
                ),
                StatCard(
                  label: 'Selesai',
                  value: '${repo.completedCount}',
                  icon: FontAwesomeIcons.circleCheck,
                  color: AppColors.success,
                ),
                StatCard(
                  label: 'Streak hari',
                  value: '${repo.currentStreak()} hari',
                  icon: FontAwesomeIcons.fire,
                  color: AppColors.accent,
                ),
                StatCard(
                  label: 'Total jarak',
                  value: '${repo.totalDistanceKm} km',
                  icon: FontAwesomeIcons.road,
                  color: AppColors.info,
                ),
              ];
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final card in cards)
                    SizedBox(
                      width: cardWidth,
                      height: 92,
                      child: card,
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Tubuh',
            trailing: IconButton(
              onPressed: () => _editBody(context, repo),
              icon: const FaIcon(FontAwesomeIcons.penToSquare, color: AppColors.purple),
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
          Card(
            child: Column(
              children: [
                ListenableBuilder(
                  listenable: BackgroundMusicService.instance,
                  builder: (context, _) {
                    final service = BackgroundMusicService.instance;
                    return Column(
                      children: [
                        SwitchListTile(
                          value: service.enabled,
                          onChanged: (value) => service.setEnabled(value),
                          secondary: FaIcon(
                            service.enabled
                                ? FontAwesomeIcons.music
                                : FontAwesomeIcons.volumeXmark,
                            color: service.enabled
                                ? AppColors.purple
                                : AppColors.textMuted,
                          ),
                          title: const Text('Musik latar'),
                          subtitle: const Text(
                            'Putar musik otomatis saat aplikasi dibuka',
                          ),
                          activeTrackColor: AppColors.primary,
                        ),
                        _VolumeSlider(
                          icon: FontAwesomeIcons.music,
                          color: AppColors.purple,
                          value: service.volume,
                          enabled: service.enabled,
                          onChanged: service.setVolume,
                        ),
                      ],
                    );
                  },
                ),
                const Divider(height: 1),
                ListenableBuilder(
                  listenable: SoundService.instance,
                  builder: (context, _) {
                    final service = SoundService.instance;
                    return Column(
                      children: [
                        SwitchListTile(
                          value: service.enabled,
                          onChanged: (value) => service.setEnabled(value),
                          secondary: FaIcon(
                            service.enabled
                                ? FontAwesomeIcons.volumeHigh
                                : FontAwesomeIcons.volumeXmark,
                            color: service.enabled
                                ? AppColors.teal
                                : AppColors.textMuted,
                          ),
                          title: const Text('Efek suara'),
                          subtitle: const Text(
                            'Bunyi saat mengetuk tombol dan aksi lainnya',
                          ),
                          activeTrackColor: AppColors.primary,
                        ),
                        _VolumeSlider(
                          icon: FontAwesomeIcons.volumeHigh,
                          color: AppColors.teal,
                          value: service.volume,
                          enabled: service.enabled,
                          onChanged: service.setVolume,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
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
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.save_alt,
                    color: AppColors.textSecondary,
                  ),
                  title: const Text('Backup data'),
                  subtitle: const Text('Simpan semua data ke file terkompresi'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => _backupData(context),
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
                  onTap: () => _importData(context, repo),
                ),
              ],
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
            onPressed: () => _confirmReset(context, repo),
            icon: const FaIcon(FontAwesomeIcons.rotate, color: AppColors.danger),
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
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

  Future<void> _editName(BuildContext context, WorkoutRepository repo) async {
    SoundService.instance.tap();
    final controller = TextEditingController(text: repo.profileName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Nama Anda'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'cth. Alex'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      await repo.setProfileName(result);
    }
  }

  Future<void> _editBody(BuildContext context, WorkoutRepository repo) async {
    SoundService.instance.tap();
    final weightController = TextEditingController(
      text: repo.profileWeight == null ? '' : trimTrailingZero(repo.profileWeight!),
    );
    final heightController = TextEditingController(
      text: repo.profileHeight == null ? '' : trimTrailingZero(repo.profileHeight!),
    );
    final waistController = TextEditingController(
      text: repo.profileWaist == null ? '' : trimTrailingZero(repo.profileWaist!),
    );

    final result = await showDialog<({double? weight, double? height, double? waist})>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Ukuran Tubuh'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: weightController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Berat Badan (kg)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: heightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Tinggi Badan (cm)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: waistController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Lingkar Pinggang (cm)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop((
              weight: _parseNumber(weightController.text),
              height: _parseNumber(heightController.text),
              waist: _parseNumber(waistController.text),
            )),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result != null) {
      await repo.setProfileBody(
        weight: result.weight,
        height: result.height,
        waist: result.waist,
      );
    }
  }

  double? _parseNumber(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) return null;
    return value;
  }

  Future<void> _backupData(BuildContext context) async {
    SoundService.instance.tap();
    try {
      final fileName = await BackupService.instance.saveBackup();
      if (!context.mounted) return;
      if (fileName == null) return; // user cancelled the dialog
      SoundService.instance.select();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cadangan tersimpan: $fileName')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan cadangan: $e')),
      );
    }
  }

  Future<void> _importData(BuildContext context, WorkoutRepository repo) async {
    SoundService.instance.tap();
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Pulihkan dari cadangan?'),
        content: const Text(
          'Seluruh data saat ini — termasuk latihan, aktivitas, dan profil — '
          'akan digantikan dengan isi file cadangan yang Anda pilih. Tindakan '
          'ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return;

    try {
      final doc = await BackupService.instance.pickBackup();
      if (!context.mounted) return;
      if (doc == null) return; // user cancelled the picker

      await repo.importData(doc.entries);
      if (!context.mounted) return;
      SoundService.instance.select();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil dipulihkan')),
      );
    } on FormatException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memulihkan data: $e')),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, WorkoutRepository repo) async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Seluruh data pengguna Anda di database lokal — termasuk latihan, '
          'aktivitas, dan profil — akan dihapus secara permanen dan tidak dapat '
          'dikembalikan. Latihan bawaan aplikasi akan tetap tersedia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Lanjut', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return;

    final confirmed = await _TypeDeleteDialog.show(context);
    if (confirmed != true || !context.mounted) return;

    SoundService.instance.delete();
    await repo.resetAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua data telah dihapus')),
      );
    }
  }
}

/// A labelled volume slider used for the background music and sound effects.
class _VolumeSlider extends StatelessWidget {
  final FaIconData icon;
  final Color color;
  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;

  const _VolumeSlider({
    required this.icon,
    required this.color,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          FaIcon(
            icon,
            size: 18,
            color: enabled ? color : AppColors.textMuted,
          ),
          Expanded(
            child: Slider(
              value: value,
              onChanged: enabled ? onChanged : null,
              min: 0,
              max: 1,
              divisions: 20,
              label: '${(value * 100).round()}%',
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Second (typing) confirmation for the destructive "delete all data" action.
/// The final button stays disabled until the user types DELETE exactly.
class _TypeDeleteDialog extends StatefulWidget {
  const _TypeDeleteDialog();

  static Future<bool> show(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => const _TypeDeleteDialog(),
        ) ??
        false;
  }

  @override
  State<_TypeDeleteDialog> createState() => _TypeDeleteDialogState();
}

class _TypeDeleteDialogState extends State<_TypeDeleteDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  bool get _matches => _controller.text == 'DELETE';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Ketik DELETE untuk melanjutkan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ini adalah langkah terakhir. Ketik "DELETE" pada kolom di bawah '
            'ini untuk mengaktifkan tombol hapus permanen.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Ketik DELETE',
              hintText: 'DELETE',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _matches ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Hapus permanen'),
        ),
      ],
    );
  }
}
