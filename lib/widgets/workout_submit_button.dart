import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The primary submit button plus its helper tip, shown at the bottom of the
/// workout form.
class WorkoutSubmitButton extends StatelessWidget {
  final bool isEdit;
  final VoidCallback onSave;

  const WorkoutSubmitButton({
    super.key,
    required this.isEdit,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilledButton(
          onPressed: onSave,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          child: Text(isEdit ? 'Simpan perubahan' : 'Tambah latihan'),
        ),
        if (!isEdit) ...[
          const SizedBox(height: 12),
          Text(
            'Tips: Anda dapat mengubah atau menghapus latihan ini nanti dari kartunya.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}
