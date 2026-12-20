import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/today_summary.dart';
import '../services/share_service.dart';
import '../theme/app_colors.dart';
import 'share_card.dart';

/// Bottom sheet that previews the share card and lets the user send it to
/// Instagram Stories, WhatsApp, the gallery, or any other app.
class ShareSheet extends StatefulWidget {
  final TodaySummary summary;

  const ShareSheet({super.key, required this.summary});

  static Future<void> show(BuildContext context, TodaySummary summary) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => ShareSheet(summary: summary),
    );
  }

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

enum _ShareTarget { instagram, whatsApp, gallery, other }

class _ShareSheetState extends State<ShareSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _busy = false;

  String get _caption {
    final s = widget.summary;
    final done = s.completedCount;
    final total = s.totalCount;
    return '🏋️ Latihan hari ini — $done/$total selesai'
        '${s.streak > 0 ? ', streak ${s.streak} hari' : ''}.'
        ' Dibuat dengan MyWorkout 💪';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.surface, AppColors.greenSoft],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.green, AppColors.greenDeep],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.green.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const FaIcon(
                      FontAwesomeIcons.shareNodes,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bagikan Latihan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ringkasan latihan Anda hari ini',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  height: 320,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.greenLight, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.green.withValues(alpha: 0.24),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: AspectRatio(
                    aspectRatio: 360 / 640,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: WorkoutShareCard(
                        summary: widget.summary,
                        boundaryKey: _boundaryKey,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _ShareTargetButton(
                label: 'Instagram Stories',
                icon: FontAwesomeIcons.solidCamera,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF833AB4),
                    Color(0xFFFD1D1D),
                    Color(0xFFFCB045),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: _busy ? null : () => _run(_ShareTarget.instagram),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ShareTargetButton(
                      label: 'WhatsApp',
                      icon: FontAwesomeIcons.whatsapp,
                      color: const Color(0xFF25D366),
                      onTap: _busy ? null : () => _run(_ShareTarget.whatsApp),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ShareTargetButton(
                      label: 'Galeri',
                      icon: FontAwesomeIcons.download,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.green, AppColors.greenDeep],
                      ),
                      onTap: _busy ? null : () => _run(_ShareTarget.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _ShareTargetButton(
                label: 'Bagikan ke aplikasi lain…',
                icon: FontAwesomeIcons.shareNodes,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.teal, AppColors.greenDeep],
                ),
                onTap: _busy ? null : () => _run(_ShareTarget.other),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _run(_ShareTarget target) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final bytes = await ShareService.instance.capturePng(_boundaryKey);
      switch (target) {
        case _ShareTarget.instagram:
          await ShareService.instance.shareToInstagramStory(bytes);
          navigator.pop();
        case _ShareTarget.whatsApp:
          await ShareService.instance.shareGeneric(bytes, _caption);
        case _ShareTarget.other:
          await ShareService.instance.shareGeneric(bytes, _caption);
        case _ShareTarget.gallery:
          await ShareService.instance.saveToGallery(bytes);
          messenger.showSnackBar(
            const SnackBar(content: Text('Tersimpan ke galeri 📸')),
          );
      }
    } on ShareUnavailableException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal membagikan latihan.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _ShareTargetButton extends StatelessWidget {
  final String label;
  final FaIconData icon;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const _ShareTargetButton({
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
