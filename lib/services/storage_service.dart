import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin JSON-over-SharedPreferences persistence layer.
class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const _workoutsKey = 'reptrack.workouts.v1';
  static const _exercisesKey = 'reptrack.exercises.v1';
  static const _logsKey = 'reptrack.logs.v1';
  static const _onboardingKey = 'reptrack.onboarding.done.v1';
  static const _dummySeededKey = 'reptrack.dummy.seeded.v1';
  static const _nameKey = 'reptrack.profile.name.v1';
  static const _weightKey = 'reptrack.profile.weight.v1';
  static const _heightKey = 'reptrack.profile.height.v1';
  static const _waistKey = 'reptrack.profile.waist.v1';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> items) async {
    await _prefs?.setString(key, jsonEncode(items));
  }

  String get workoutsKey => _workoutsKey;
  String get exercisesKey => _exercisesKey;
  String get logsKey => _logsKey;

  bool getBool(String key, [bool fallback = false]) => _prefs?.getBool(key) ?? fallback;

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  String? getString(String key) => _prefs?.getString(key);

  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  bool get onboardingDone => getBool(_onboardingKey);

  Future<void> markOnboardingDone() => setBool(_onboardingKey, true);

  bool get dummySeeded => getBool(_dummySeededKey);

  Future<void> markDummySeeded() => setBool(_dummySeededKey, true);

  String? get profileName => getString(_nameKey);

  Future<void> setProfileName(String name) => setString(_nameKey, name);

  double? get profileWeight => _prefs?.getDouble(_weightKey);

  double? get profileHeight => _prefs?.getDouble(_heightKey);

  double? get profileWaist => _prefs?.getDouble(_waistKey);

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

  Future<void> clear() async {
    await _prefs?.clear();
  }
}
