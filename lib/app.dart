import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'config/app_config.dart';
import 'feature_tour/feature_tour_controller.dart';
import 'feature_tour/feature_tour_keys.dart';
import 'feature_tour/feature_tour_showcase.dart';
import 'feature_tour/feature_tour_steps.dart';
import 'screens/add_workout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/schedule_screen.dart';
import 'services/sound_service.dart';
import 'services/workout_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/app_scope.dart';
import 'widgets/environment_banner.dart';

class MyWorkoutApp extends StatelessWidget {
  final WorkoutRepository repository;

  const MyWorkoutApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      repository: repository,
      child: ListenableBuilder(
        listenable: repository,
        builder: (context, _) {
          return MaterialApp(
            title: 'MyWorkout',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            builder: (context, child) {
              if (AppConfig.instance.isProduction) return child!;
              return Column(
                children: [
                  const EnvironmentBanner(),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: child!,
                    ),
                  ),
                ],
              );
            },
            home: repository.onboardingDone
                ? const HomeShell()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  late final FeatureTourController _featureTour;

  static const List<Widget> _screens = [
    HomeScreen(),
    ScheduleScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _featureTour = FeatureTourController(
      steps: FeatureTourSteps.all,
      onSwitchTab: _switchTab,
      onFinished: _finishTour,
    );
    _featureTour.register();
    if (!AppScope.read(context).featureTourDone) {
      _featureTour.start();
    }
  }

  @override
  void dispose() {
    _featureTour.unregister();
    super.dispose();
  }

  void _switchTab(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  Future<void> _finishTour() async {
    await AppScope.read(context).markFeatureTourDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      floatingActionButton: (_index == 0 || _index == 1)
          ? showcaseTarget(
              FeatureTourKeys.homeFab,
              FloatingActionButton(
                onPressed: _openAdd,
                tooltip: 'Tambah latihan',
                child: const FaIcon(FontAwesomeIcons.plus),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          SoundService.instance.tap();
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.house),
            selectedIcon: FaIcon(FontAwesomeIcons.solidHouse),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.calendar),
            selectedIcon: FaIcon(FontAwesomeIcons.solidCalendar),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.user),
            selectedIcon: FaIcon(FontAwesomeIcons.solidUser),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _openAdd() {
    SoundService.instance.tap();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AddWorkoutScreen()));
  }
}
