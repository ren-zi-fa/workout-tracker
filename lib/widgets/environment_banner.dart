import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

/// Small banner shown only in non-production environments so developers and
/// testers can tell at a glance that dummy data is active.
///
/// It is omitted entirely in production.
class EnvironmentBanner extends StatelessWidget {
  const EnvironmentBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.instance;
    final background = config.isStaging
        ? const Color(0xFFEA580C) // orange for staging
        : const Color(0xFFF59E0B); // amber for development

    return Material(
      color: background,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FaIcon(
                FontAwesomeIcons.flask,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                '${config.name.toUpperCase()} · data dummy',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
