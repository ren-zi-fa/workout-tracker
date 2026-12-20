import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:personal_workout_tracker/services/backup_service.dart';
import 'package:personal_workout_tracker/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('StorageService export/import round-trips every value type', () async {
    final storage = StorageService.instance;
    await storage.init();
    await storage.setString('s', 'halo');
    await storage.setBool('b', true);
    await storage.setProfileBody(weight: 72.5, height: 175, waist: 80);
    await storage.writeJsonList('list', [
      {'id': 'w_1', 'target': 10},
    ]);

    final entries = storage.exportAll();
    expect(entries, isNotEmpty);

    // Wipe and restore, then confirm the values survived.
    await storage.clear();
    await storage.importEntries(entries);

    expect(storage.getString('s'), 'halo');
    expect(storage.getBool('b'), isTrue);
    expect(storage.profileWeight, 72.5);
    expect(storage.readJsonList('list').single['id'], 'w_1');
  });

  test('BackupService compresses and round-trips a full backup', () async {
    final storage = StorageService.instance;
    await storage.init();
    await storage.writeJsonList(storage.workoutsKey, [
      {'id': 'w_1', 'exerciseId': 'ex_1', 'metric': 'reps', 'target': 10},
    ]);
    await storage.writeJsonList(storage.logsKey, [
      {'id': 'log_1', 'workoutId': 'w_1', 'value': 8, 'completed': true},
    ]);

    final bytes = await BackupService.instance.buildBackup();

    // The file must actually be a zip archive containing backup.json.
    final archive = ZipDecoder().decodeBytes(bytes);
    expect(archive.files.map((f) => f.name), contains('backup.json'));
    final payload = utf8.decode(archive.files.first.readBytes()!);
    expect(payload, contains('"app":"myworkout"'));
    expect(payload, contains('reptrack.workouts.v1'));

    // Decoding via the service yields the same entries.
    final doc = BackupService.instance.decodeBackup(bytes);
    expect(doc, isNotNull);
    expect(doc.entries, isNotEmpty);

    // Restoring into a clean store reproduces the original data.
    await storage.clear();
    await storage.importEntries(doc.entries);
    expect(storage.readJsonList(storage.workoutsKey).single['id'], 'w_1');
    expect(storage.readJsonList(storage.logsKey).single['completed'], true);
  });

  test('decodeBackup rejects a foreign payload', () async {
    final bytes = await BackupService.instance.buildBackup();
    // A non-MyWorkout JSON body must be rejected.
    final foreign = Uint8List.fromList(
      utf8.encode(jsonEncode({'app': 'other'})),
    );
    expect(
      () => BackupService.instance.decodeBackup(foreign),
      throwsA(isA<FormatException>()),
    );
    expect(bytes, isNotEmpty);
  });

  test(
    'importEntries rejects malformed entries without writing anything',
    () async {
      final storage = StorageService.instance;
      await storage.init();
      await storage.setString('keep', 'safe');

      await expectLater(
        storage.importEntries([
          {'key': 'bad', 'type': 'int', 'value': 'not-a-number'},
        ]),
        throwsA(isA<FormatException>()),
      );

      // The existing data must remain untouched.
      expect(storage.getString('keep'), 'safe');
    },
  );

  test('replaceAll validates before clearing existing data', () async {
    final storage = StorageService.instance;
    await storage.init();
    await storage.setString('keep', 'safe');

    await expectLater(
      storage.replaceAll([
        {'key': 'new', 'type': 'string', 'value': 'ok'},
        {'key': 'bad', 'type': 'int', 'value': 'not-a-number'},
      ]),
      throwsA(isA<FormatException>()),
    );

    // Nothing may be cleared or partially written when validation fails.
    expect(storage.getString('keep'), 'safe');
    expect(storage.getString('new'), isNull);
  });
}
