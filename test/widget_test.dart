import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:personal_workout_tracker/app.dart';
import 'package:personal_workout_tracker/config/app_config.dart';
import 'package:personal_workout_tracker/data/exercise_library.dart';
import 'package:personal_workout_tracker/services/workout_repository.dart';
import 'package:personal_workout_tracker/utils/formatters.dart';

/// No-op notification platform so reminder sync during repository updates
/// does not hit the unregistered native plugin in widget tests.
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform {
  @override
  Future<void> cancel({required int id}) async {}
}

void main() {
  setUp(() {
    AppConfig.overrideForTesting(AppEnvironment.development);
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
  });

  testWidgets('Onboarding shows on first launch and completes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();
    // Isolate this test from the interactive feature tour.
    await repository.markFeatureTourDone();

    await tester.pumpWidget(MyWorkoutApp(repository: repository));
    await tester.pumpAndSettle();

    // First launch should show onboarding, not the shell.
    expect(find.text('Selamat Datang di MyWorkout'), findsOneWidget);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    // After completing, the navigation shell appears.
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('MyWorkout boots and shows the navigation shell', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();
    await repository.completeOnboarding(name: 'Alex');
    // Isolate this test from the interactive feature tour.
    await repository.markFeatureTourDone();

    await tester.pumpWidget(MyWorkoutApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Jadwal'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });

  testWidgets('Feature tour shows on first launch and can be skipped', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();
    await repository.completeOnboarding(name: 'Alex');

    await tester.pumpWidget(MyWorkoutApp(repository: repository));
    await tester.pumpAndSettle();

    // The first coach mark is shown.
    expect(find.text('Latihan Baru'), findsOneWidget);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    // The tour is dismissed and its completion is persisted.
    expect(find.text('Latihan Baru'), findsNothing);
    expect(repository.featureTourDone, isTrue);
  });

  testWidgets('Feature tour does not show for returning users', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();
    await repository.completeOnboarding(name: 'Alex');
    await repository.markFeatureTourDone();

    await tester.pumpWidget(MyWorkoutApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Latihan Baru'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Feature tour can be completed to the end', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();
    await repository.completeOnboarding(name: 'Alex');

    await tester.pumpWidget(MyWorkoutApp(repository: repository));
    await tester.pumpAndSettle();

    // Advance through every step, then finish on the last one.
    for (var i = 0; i < 5; i++) {
      expect(find.text('Lanjut'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Selesai'), findsOneWidget);
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect(repository.featureTourDone, isTrue);
  });

  testWidgets('Development seeds dummy data', (_) async {
    AppConfig.overrideForTesting(AppEnvironment.development);
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();

    expect(repository.workouts, isNotEmpty);
    expect(repository.workouts.every((w) => w.isDummy), isTrue);
    expect(repository.logs, isNotEmpty);
    expect(repository.logs.every((l) => l.isDummy), isTrue);
  });

  testWidgets('Editing a workout from its card opens edit mode and saves', (
    tester,
  ) async {
    AppConfig.overrideForTesting(AppEnvironment.production);
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();
    await repository.completeOnboarding(name: 'Alex');
    await repository.markFeatureTourDone();

    final exercise = ExerciseLibrary.predefined.first;
    await repository.addWorkout(
      exerciseId: exercise.id,
      metric: exercise.metric,
      target: exercise.defaultTarget,
      sets: exercise.defaultSets,
      date: normalizeDay(DateTime.now()),
    );

    await tester.pumpWidget(MyWorkoutApp(repository: repository));
    await tester.pumpAndSettle();

    // Open edit mode from the pencil action on the workout card.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Ubah latihan'), findsOneWidget);
    expect(find.text('Simpan perubahan'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Repetisi'), '12');
    final saveButton = find.text('Simpan perubahan');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Ubah latihan'), findsNothing);
    expect(repository.workouts.single.target, 12);

    // Let the success banner's auto-dismiss timer finish.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('Production starts without dummy data', (_) async {
    AppConfig.overrideForTesting(AppEnvironment.production);
    SharedPreferences.setMockInitialValues({});
    final repository = WorkoutRepository();
    await repository.load();

    expect(repository.workouts, isEmpty);
    expect(repository.logs, isEmpty);
  });
}
