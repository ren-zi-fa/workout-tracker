import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../services/background_music_service.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import 'volume_slider.dart';

/// The "Musik & Suara" settings card with toggles and volume sliders for the
/// background music and the UI sound effects.
class AudioSettingsCard extends StatelessWidget {
  const AudioSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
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
                    activeThumbColor: AppColors.purple,
                    activeTrackColor: AppColors.purple.withValues(alpha: 0.4),
                  ),
                  VolumeSlider(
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
                    activeThumbColor: AppColors.teal,
                    activeTrackColor: AppColors.teal.withValues(alpha: 0.4),
                  ),
                  VolumeSlider(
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
    );
  }
}
