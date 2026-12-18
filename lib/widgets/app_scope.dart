import 'package:material_ui/material_ui.dart';

import '../services/workout_repository.dart';

/// Exposes the [WorkoutRepository] to the widget tree and rebuilds dependents
/// whenever the repository notifies.
class AppScope extends InheritedNotifier<WorkoutRepository> {
  const AppScope({
    super.key,
    required WorkoutRepository repository,
    required super.child,
  }) : super(notifier: repository);

  static WorkoutRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in context');
    return scope!.notifier!;
  }

  /// Non-dependency lookup. Safe to call from [State.initState].
  static WorkoutRepository read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in context');
    return scope!.notifier!;
  }
}
