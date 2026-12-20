import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A share-destination button (Instagram, WhatsApp, gallery, …) with a colored
/// icon badge.
class ShareTargetButton extends StatelessWidget {
  final String label;
  final FaIconData icon;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const ShareTargetButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.surface, AppColors.greenSoft],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.greenLight, width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.green.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Badge(icon: icon, color: color, gradient: gradient),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final FaIconData icon;
  final Color? color;
  final Gradient? gradient;

  const _Badge({required this.icon, this.color, this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FaIcon(icon, size: 15, color: Colors.white),
    );
  }
}
