import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/workout_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = WorkoutRepository();
  await repository.load();
  runApp(RepTrackApp(repository: repository));
}
