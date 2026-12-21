import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:personal_workout_tracker/models/today_summary.dart';
import 'package:personal_workout_tracker/widgets/share_card.dart';

void main() {
  testWidgets('Share card fits workouts without overflowing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final count in [0, 1, 5, 9, 10, 11, 20]) {
      final items = List.generate(
        count,
        (i) => TodayWorkoutItem(
          name: 'Latihan Nomor $i',
          asset: 'push_up',
          targetLabel: '3 × 10 rep',
          valueLabel: '2/3 set',
          completed: i.isEven,
        ),
      );
      final summary = TodaySummary(
        date: DateTime(2026, 12, 21),
        profileName: 'Renzi',
        streak: 7,
        items: items,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: WorkoutShareCard(summary: summary, boundaryKey: GlobalKey()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'count=$count should not overflow',
      );

      final hidden = count > 10 ? count - 10 : 0;
      if (hidden > 0) {
        expect(find.text('+$hidden lainnya'), findsOneWidget);
      } else {
        expect(find.textContaining('lainnya'), findsNothing);
      }
    }
  });
}
