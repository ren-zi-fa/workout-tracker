import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'storage_service.dart';

/// Plays the bundled background music on a loop while the app runs.
///
/// The music starts automatically when the app launches (unless the user has
/// turned it off in the profile) and keeps looping until disabled or the app
/// is closed. A singleton [ChangeNotifier] so the profile toggle can react to
/// state changes.
class BackgroundMusicService extends ChangeNotifier {
  BackgroundMusicService._();

  static final BackgroundMusicService instance = BackgroundMusicService._();

  static const String _assetPath = 'audio/background_music.mp3';

  final AudioPlayer _player = AudioPlayer();

  bool _enabled = true;
  bool _initialized = false;
  double _volume = 0.8;

  bool get enabled => _enabled;
  double get volume => _volume;

  /// Loads the saved preference and starts playback when enabled.
  ///
  /// Must be called after [StorageService.init] has run (i.e. after the
  /// repository has loaded).
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    _enabled = StorageService.instance.musicEnabled;
    _volume = StorageService.instance.musicVolume;
    if (_enabled) {
      await play();
    }
  }

  /// Starts looping playback of the background music asset.
  Future<void> play() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(_volume);
    await _player.play(AssetSource(_assetPath));
  }

  /// Stops playback.
  Future<void> stop() => _player.stop();

  /// Sets the background music volume (0..1) and persists it.
  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0).toDouble();
    await StorageService.instance.setMusicVolume(_volume);
    await _player.setVolume(_volume);
    notifyListeners();
  }

  /// Enables or disables the background music and persists the preference.
  Future<void> setEnabled(bool value) async {
    if (_enabled == value) return;
    _enabled = value;
    await StorageService.instance.setMusicEnabled(value);
    if (value) {
      await play();
    } else {
      await stop();
    }
    notifyListeners();
  }

  Future<void> toggle() => setEnabled(!_enabled);
}
