import 'package:material_ui/material_ui.dart';

import '../services/backup_service.dart';
import '../services/sound_service.dart';
import '../services/workout_repository.dart';
import 'app_notification.dart';
import 'confirm_dialog.dart';
import 'type_delete_dialog.dart';

/// Saves a backup file and reports the result.
Future<void> backupData(BuildContext context) async {
  SoundService.instance.tap();
  try {
    final fileName = await BackupService.instance.saveBackup();
    if (!context.mounted) return;
    if (fileName == null) return; // user cancelled the dialog
    SoundService.instance.select();
    AppNotification.show(
      context,
      'Cadangan tersimpan: $fileName',
      type: AppNotificationType.success,
    );
  } catch (e) {
    if (!context.mounted) return;
    AppNotification.show(
      context,
      'Gagal menyimpan cadangan: $e',
      type: AppNotificationType.error,
    );
  }
}

/// Confirms and restores data from a backup file.
Future<void> importData(BuildContext context, WorkoutRepository repo) async {
  SoundService.instance.tap();
  final proceed = await showConfirmDialog(
    context,
    title: 'Pulihkan dari cadangan?',
    message:
        'Seluruh data saat ini — termasuk latihan, aktivitas, dan profil — '
        'akan digantikan dengan isi file cadangan yang Anda pilih. Tindakan '
        'ini tidak dapat dibatalkan.',
    confirmLabel: 'Lanjut',
  );
  if (!proceed || !context.mounted) return;

  try {
    final doc = await BackupService.instance.pickBackup();
    if (!context.mounted) return;
    if (doc == null) return; // user cancelled the picker

    await repo.importData(doc.entries);
    if (!context.mounted) return;
    SoundService.instance.select();
    AppNotification.show(
      context,
      'Data berhasil dipulihkan',
      type: AppNotificationType.success,
    );
  } on FormatException catch (e) {
    if (!context.mounted) return;
    AppNotification.show(context, e.message, type: AppNotificationType.error);
  } catch (e) {
    if (!context.mounted) return;
    AppNotification.show(
      context,
      'Gagal memulihkan data: $e',
      type: AppNotificationType.error,
    );
  }
}

/// Confirms and permanently erases all user data (with a typed confirmation).
Future<void> confirmResetAllData(
  BuildContext context,
  WorkoutRepository repo,
) async {
  final proceed = await showConfirmDialog(
    context,
    title: 'Hapus semua data?',
    message:
        'Seluruh data pengguna Anda di database lokal — termasuk latihan, '
        'aktivitas, dan profil — akan dihapus secara permanen dan tidak dapat '
        'dikembalikan. Latihan bawaan aplikasi akan tetap tersedia.',
    confirmLabel: 'Lanjut',
    destructive: true,
  );
  if (!proceed || !context.mounted) return;

  final confirmed = await TypeDeleteDialog.show(context);
  if (!confirmed || !context.mounted) return;

  SoundService.instance.delete();
  await repo.resetAllData();
  if (context.mounted) {
    AppNotification.show(
      context,
      'Semua data telah dihapus',
      type: AppNotificationType.warning,
    );
  }
}
