import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'storage_service.dart';

/// Plays short UI sound effects for common actions.
///
/// Each action has its own variation:
/// - [tap]      — generic button press (navigation, steppers)
/// - [select]   — selecting an exercise / positive confirmation
/// - [delete]   — removing a workout, exercise or data
/// - [schedule] — picking a day, date or setting a reminder
///
/// Uses [AudioPool] for low-latency, overlapping playback. A singleton
/// [ChangeNotifier] so the profile toggle can react to state changes.
class SoundService extends ChangeNotifier {
  SoundService._();

  static final SoundService instance = SoundService._();

  AudioPool? _tap;
  AudioPool? _select;
  AudioPool? _delete;
  AudioPool? _schedule;

  bool _enabled = true;
  bool _initialized = false;
  double _volume = 1.0;

  bool get enabled => _enabled;
  double get volume => _volume;

  /// Loads the saved preference and pre-loads every sound asset.
  ///
  /// Must be called after [StorageService.init] has run (i.e. after the
  /// repository has loaded).
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    _enabled = StorageService.instance.soundEffectsEnabled;
    _volume = StorageService.instance.sfxVolume;

    _tap = await _pool('audio/tap.mp3');
    _select = await _pool('audio/select.mp3');
    _delete = await _pool('audio/delete.mp3');
    _schedule = await _pool('audio/schedule.mp3');
  }

  Future<AudioPool> _pool(String path) => AudioPool.create(
        source: AssetSource(path),
        maxPlayers: 4,
        // Mix SFX alongside the background music instead of requesting audio
        // focus, otherwise playing an effect would permanently stop the music
        // (Android sends AUDIOFOCUS_LOSS to the music player).
        audioContext: AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );

  /// Enables or disables all sound effects and persists the preference.
  Future<void> setEnabled(bool value) async {
    if (_enabled == value) return;
    _enabled = value;
    await StorageService.instance.setSoundEffectsEnabled(value);
    notifyListeners();
  }

  /// Sets the sound effects volume (0..1) and persists it.
  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0).toDouble();
    await StorageService.instance.setSfxVolume(_volume);
    notifyListeners();
  }

  Future<void> toggle() => setEnabled(!_enabled);

  void tap() => _play(_tap);
  void select() => _play(_select);
  void delete() => _play(_delete);
  void schedule() => _play(_schedule);

  void _play(AudioPool? pool) {
    if (!_enabled || pool == null) return;
    unawaited(pool.start(volume: _volume));
  }
}
