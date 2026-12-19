import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/background_music_service.dart';
import 'services/sound_service.dart';
import 'services/workout_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = WorkoutRepository();
  await repository.load();
  await BackgroundMusicService.instance.init();
  await SoundService.instance.init();
  runApp(MyWorkoutApp(repository: repository));
}
