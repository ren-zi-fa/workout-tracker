import '../config/app_config.dart';
import '../services/storage_service.dart';
import 'dummy_data.dart';

/// Seeds the local database with dummy data for development and staging.
///
/// - Never runs in production ([AppConfig.allowDummyData] is false there).
/// - Idempotent: a persistent "seeded" flag guarantees it runs at most once,
///   so reopening the app does not create duplicate rows.
/// - Only seeds the profile when the user has not set one yet, so it never
///   overwrites user data.
class DatabaseSeeder {
  const DatabaseSeeder(this.storage);

  final StorageService storage;

  /// Seeds dummy data if the environment allows it and it has not been seeded
  /// yet. Returns true when data was actually written.
  Future<bool> seedIfNeeded() async {
    if (!AppConfig.instance.allowDummyData) return false;
    if (storage.dummySeeded) return false;

    final dummyWorkouts = DummyData.buildWorkouts();
    final dummyLogs = DummyData.buildLogs(dummyWorkouts);

    // Copy into growable lists (readJsonList may return a fixed empty list).
    final workouts = [...storage.readJsonList(storage.workoutsKey)];
    final logs = [...storage.readJsonList(storage.logsKey)];

    workouts.addAll(dummyWorkouts.map((w) => w.toJson()));
    logs.addAll(dummyLogs.map((l) => l.toJson()));

    await storage.writeJsonList(storage.workoutsKey, workouts);
    await storage.writeJsonList(storage.logsKey, logs);

    // Only fill the profile when the user hasn't provided their own.
    if (storage.profileName == null) {
      await storage.setProfileName(DummyData.profileName);
      await storage.setProfileBody(
        weight: DummyData.profileWeight,
        height: DummyData.profileHeight,
        waist: DummyData.profileWaist,
      );
    }

    await storage.markDummySeeded();
    return true;
  }
}
