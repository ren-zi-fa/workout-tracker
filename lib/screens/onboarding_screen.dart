import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/validation.dart';
import '../widgets/app_notification.dart';
import '../widgets/app_scope.dart';

/// First-launch onboarding: a short welcome and a form to capture basic
/// profile info (name + body metrics). Shown only until the user completes it.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _waistController = TextEditingController();

  int _page = 0;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _waistController.dispose();
    super.dispose();
  }

  void _next() {
    SoundService.instance.tap();
    _controller.animateToPage(
      1,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    if (_saving) return;

    // Validate the body fields up front: empty is allowed (skip), but an
    // unparseable or out-of-range value must be rejected instead of silently
    // dropped or stored as bad data.
    final checks = [
      parseBoundedNumber(
        _weightController.text,
        label: 'Berat badan',
        min: minWeightKg,
        max: maxWeightKg,
      ),
      parseBoundedNumber(
        _heightController.text,
        label: 'Tinggi badan',
        min: minHeightCm,
        max: maxHeightCm,
      ),
      parseBoundedNumber(
        _waistController.text,
        label: 'Lingkar pinggang',
        min: minWaistCm,
        max: maxWaistCm,
      ),
    ];
    for (final c in checks) {
      if (c.error != null) {
        AppNotification.show(
          context,
          c.error!,
          type: AppNotificationType.warning,
        );
        return;
      }
    }

    setState(() => _saving = true);
    SoundService.instance.select();

    final repo = AppScope.of(context);
    await repo.completeOnboarding(
      name: _nameController.text,
      weight: checks[0].value,
      height: checks[1].value,
      waist: checks[2].value,
    );
    // The app shell swaps in automatically once onboardingDone flips.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [_buildWelcome(context), _buildForm(context)],
              ),
            ),
            _DotsIndicator(active: _page, count: 2),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const FaIcon(
              FontAwesomeIcons.dumbbell,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Selamat Datang di MyWorkout',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Rencanakan latihan Anda, tetap konsisten, dan pantau progres Anda — semua dalam satu tempat yang rapi.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Mulai'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: _finish, child: const Text('Lewati')),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ListView(
        children: [
          const SizedBox(height: 24),
          Text(
            'Ceritakan tentang Anda',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ini membantu mempersonalisasi profil Anda. Anda dapat mengubahnya kapan saja.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama',
              hintText: 'cth. Alex',
              prefixIcon: FaIcon(FontAwesomeIcons.user),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Berat Badan',
              suffixText: 'kg',
              prefixIcon: FaIcon(FontAwesomeIcons.weightScale),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _heightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Tinggi Badan',
              suffixText: 'cm',
              prefixIcon: FaIcon(FontAwesomeIcons.rulerVertical),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _waistController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Lingkar Pinggang',
              suffixText: 'cm',
              prefixIcon: FaIcon(FontAwesomeIcons.ruler),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _finish,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_saving ? 'Menyimpan…' : 'Selesai'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _saving ? null : _finish,
            child: const Text('Lewati'),
          ),
        ],
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final int active;
  final int count;

  const _DotsIndicator({required this.active, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: active == i ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: active == i ? AppColors.primary : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
