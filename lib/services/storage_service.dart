import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

part 'storage_service_backup.dart';

/// Thin JSON-over-SharedPreferences persistence layer.
class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const _workoutsKey = 'reptrack.workouts.v1';
  static const _exercisesKey = 'reptrack.exercises.v1';
  static const _logsKey = 'reptrack.logs.v1';
  static const _onboardingKey = 'reptrack.onboarding.done.v1';
  static const _featureTourKey = 'reptrack.feature_tour.done.v1';
  static const _dummySeededKey = 'reptrack.dummy.seeded.v1';
  static const _nameKey = 'reptrack.profile.name.v1';
  static const _weightKey = 'reptrack.profile.weight.v1';
  static const _heightKey = 'reptrack.profile.height.v1';
  static const _waistKey = 'reptrack.profile.waist.v1';
  static const _musicKey = 'reptrack.music.enabled.v1';
  static const _soundKey = 'reptrack.sound.enabled.v1';
  static const _musicVolumeKey = 'reptrack.music.volume.v1';
  static const _soundVolumeKey = 'reptrack.sound.volume.v1';
  static const _createdAtKey = 'reptrack.profile.created.v1';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<Map<String, dynamic>> readJsonList(String key) {
    final prefs = _prefs;
    if (prefs == null) return const [];
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (_) {
      // A single corrupt key must never make the app unopenable: keep the raw
      // payload for diagnosis and start with an empty list for this key.
      prefs.setString('$key.corrupt', raw);
      return const [];
    }
  }

  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    await _prefs?.setString(key, jsonEncode(items));
  }

  String get workoutsKey => _workoutsKey;
  String get exercisesKey => _exercisesKey;
  String get logsKey => _logsKey;

  bool getBool(String key, [bool fallback = false]) =>
      _prefs?.getBool(key) ?? fallback;

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  String? getString(String key) => _prefs?.getString(key);

  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  bool get onboardingDone => getBool(_onboardingKey);

  Future<void> markOnboardingDone() => setBool(_onboardingKey, true);

  /// Whether the first-time interactive feature tour has been finished or
  /// skipped. Kept separate from [onboardingDone] so the coach-mark tour can be
  /// toggled independently from the profile-collection onboarding.
  bool get featureTourDone => getBool(_featureTourKey);

  Future<void> markFeatureTourDone() => setBool(_featureTourKey, true);

  bool get dummySeeded => getBool(_dummySeededKey);

  Future<void> markDummySeeded() => setBool(_dummySeededKey, true);

  String? get profileName => getString(_nameKey);

  Future<void> setProfileName(String name) => setString(_nameKey, name);

  double? get profileWeight => _prefs?.getDouble(_weightKey);

  double? get profileHeight => _prefs?.getDouble(_heightKey);

  double? get profileWaist => _prefs?.getDouble(_waistKey);

  /// When the user first started using the app (backfilled once on first load).
  DateTime? get profileCreatedAt {
    final raw = _prefs?.getString(_createdAtKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setProfileCreatedAt(DateTime value) =>
      setString(_createdAtKey, value.toIso8601String());

  Future<void> setProfileBody({
    double? weight,
    double? height,
    double? waist,
  }) async {
    await _writeNullableDouble(_weightKey, weight);
    await _writeNullableDouble(_heightKey, height);
    await _writeNullableDouble(_waistKey, waist);
  }

  Future<void> _writeNullableDouble(String key, double? value) async {
    if (value == null) {
      await _prefs?.remove(key);
    } else {
      await _prefs?.setDouble(key, value);
    }
  }

  /// Whether the background music is enabled. Defaults to on.
  bool get musicEnabled => getBool(_musicKey, true);

  Future<void> setMusicEnabled(bool value) => setBool(_musicKey, value);

  /// Whether the UI sound effects are enabled. Defaults to off on first
  /// launch so only the background music plays out of the box.
  bool get soundEffectsEnabled => getBool(_soundKey, false);

  Future<void> setSoundEffectsEnabled(bool value) => setBool(_soundKey, value);

  /// Background music volume in the 0..1 range. Defaults to 0.8.
  double get musicVolume => _prefs?.getDouble(_musicVolumeKey) ?? 0.8;

  Future<void> setMusicVolume(double value) async {
    await _prefs?.setDouble(_musicVolumeKey, value);
  }

  /// Sound effects volume in the 0..1 range. Defaults to 1.0.
  double get sfxVolume => _prefs?.getDouble(_soundVolumeKey) ?? 1.0;

  Future<void> setSfxVolume(double value) async {
    await _prefs?.setDouble(_soundVolumeKey, value);
  }

  Future<void> clear() async {
    await _prefs?.clear();
  }

  // ---------------------------------------------------------------------------
  // Backup / restore
  // ---------------------------------------------------------------------------

  /// Exports every persisted key/value as a typed, JSON-safe list of entries.
  List<Map<String, dynamic>> exportAll() {
    final prefs = _prefs;
    if (prefs == null) return const [];
    return exportPrefsEntries(prefs);
  }

  /// Writes the given typed entries (as produced by [exportAll]) into storage.
  ///
  /// Every entry is validated up front so the write is all-or-nothing: a
  /// malformed entry causes a [FormatException] before any value is written.
  Future<void> importEntries(List<Map<String, dynamic>> entries) async {
    final prefs = _prefs;
    if (prefs == null) return;
    await importEntriesInto(prefs, entries);
  }

  /// Replaces the entire persisted state with [entries] (validate, then clear,
  /// then write), so a corrupt backup never wipes existing data.
  Future<void> replaceAll(List<Map<String, dynamic>> entries) async {
    final prefs = _prefs;
    if (prefs == null) return;
    await replaceAllIn(prefs, entries);
  }

  /// Estimated size (in bytes) of all data currently persisted by the app.
  int get dataSizeBytes {
    final prefs = _prefs;
    if (prefs == null) return 0;
    return estimateDataSizeBytes(prefs);
  }
}
