import 'package:material_ui/material_ui.dart';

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
                icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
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
                  icon: Icons.fitness_center,
                ),
                StatCard(
                  label: 'Selesai',
                  value: '${repo.completedCount}',
                  icon: Icons.check_circle_outline,
                ),
                StatCard(
                  label: 'Streak hari',
                  value: '${repo.currentStreak()} hari',
                  icon: Icons.local_fire_department,
                ),
                StatCard(
                  label: 'Total jarak',
                  value: '${repo.totalDistanceKm} km',
                  icon: Icons.route_outlined,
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
              icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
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
          const SectionHeader(title: 'Tentang'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _row(context, 'Aplikasi', 'RepTrack'),
                  const Divider(height: 24),
                  _row(context, 'Versi', '1.0.0'),
                  const Divider(height: 24),
                  _row(context, 'Penyimpanan', 'Hanya di perangkat'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context, repo),
            icon: const Icon(Icons.restart_alt, color: AppColors.danger),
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

  Future<void> _confirmReset(BuildContext context, WorkoutRepository repo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Ini akan menghapus semua latihan dan aktivitas Anda secara permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await repo.resetAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua data telah dihapus')),
        );
      }
    }
  }
}
