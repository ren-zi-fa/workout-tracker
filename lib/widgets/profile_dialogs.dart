import 'package:material_ui/material_ui.dart';

import '../services/sound_service.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/validation.dart';

/// Prompts for a new profile name and persists it when non-empty.
Future<void> showEditNameDialog(
  BuildContext context,
  WorkoutRepository repo,
) async {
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

/// Prompts for body metrics (weight/height/waist) with validation, then
/// persists any provided values.
Future<void> showEditBodyDialog(
  BuildContext context,
  WorkoutRepository repo,
) async {
  SoundService.instance.tap();
  final weightController = TextEditingController(
    text: repo.profileWeight == null
        ? ''
        : trimTrailingZero(repo.profileWeight!),
  );
  final heightController = TextEditingController(
    text: repo.profileHeight == null
        ? ''
        : trimTrailingZero(repo.profileHeight!),
  );
  final waistController = TextEditingController(
    text: repo.profileWaist == null ? '' : trimTrailingZero(repo.profileWaist!),
  );

  // Declared here (not inside the StatefulBuilder) so it survives rebuilds.
  String? errorText;
  final result =
      await showDialog<({double? weight, double? height, double? waist})>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            void save() {
              final checks = [
                parseBoundedNumber(
                  weightController.text,
                  label: 'Berat badan',
                  min: minWeightKg,
                  max: maxWeightKg,
                ),
                parseBoundedNumber(
                  heightController.text,
                  label: 'Tinggi badan',
                  min: minHeightCm,
                  max: maxHeightCm,
                ),
                parseBoundedNumber(
                  waistController.text,
                  label: 'Lingkar pinggang',
                  min: minWaistCm,
                  max: maxWaistCm,
                ),
              ];
              for (final c in checks) {
                if (c.error != null) {
                  setDialogState(() => errorText = c.error);
                  return;
                }
              }
              Navigator.of(context).pop((
                weight: checks[0].value,
                height: checks[1].value,
                waist: checks[2].value,
              ));
            }

            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text('Ukuran Tubuh'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: weightController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Berat Badan (kg)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: heightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Tinggi Badan (cm)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: waistController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Lingkar Pinggang (cm)',
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(onPressed: save, child: const Text('Simpan')),
              ],
            );
          },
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
