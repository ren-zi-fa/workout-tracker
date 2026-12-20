import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/background_music_service.dart';
import 'services/sound_service.dart';
import 'services/workout_repository.dart';
import 'widgets/saitama_loading_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootstrapApp());
}

/// Bootstraps the app: shows the Saitama loading animation while the
/// repository and audio services initialize, then hands off to [MyWorkoutApp].
class BootstrapApp extends StatefulWidget {
  const BootstrapApp({super.key});

  @override
  State<BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<BootstrapApp> {
  /// Minimum time the loading screen stays visible so the sprite animation is
  /// actually seen even when initialization completes almost instantly.
  static const Duration _minimumSplashDuration = Duration(milliseconds: 1400);

  WorkoutRepository? _repository;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final repository = WorkoutRepository();
    final init = () async {
      await repository.load();
      await BackgroundMusicService.instance.init();
      await SoundService.instance.init();
    }();

    await Future.wait([
      init,
      Future<void>.delayed(_minimumSplashDuration),
    ]);

    if (!mounted) return;
    setState(() => _repository = repository);
  }

  @override
  Widget build(BuildContext context) {
    final repository = _repository;
    if (repository == null) {
      return const SaitamaLoadingScreen();
    }
    return MyWorkoutApp(repository: repository);
  }
}
