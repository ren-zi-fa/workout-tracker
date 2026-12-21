import 'package:material_ui/material_ui.dart';
import 'package:showcaseview/showcaseview.dart';

import '../theme/app_colors.dart';
import 'feature_tour_controller.dart';
import 'feature_tour_step.dart';
import 'feature_tour_steps.dart';

/// Wraps [child] in a themed [Showcase] coach mark for the tour step whose
/// target is identified by [key].
///
/// The title, description, highlight shape and auto-scroll behaviour are read
/// from [FeatureTourSteps] so the copy lives in a single place. Screens only
/// call this helper with their target's key and the widget to highlight.
Widget showcaseTarget(GlobalKey key, Widget child) {
  final step = FeatureTourSteps.byKey(key);

  return Showcase(
    key: key,
    title: step?.title,
    description: step?.description,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 17,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    descTextStyle: TextStyle(
      color: AppColors.greenLight,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.45,
    ),
    titleTextAlign: TextAlign.start,
    descriptionTextAlign: TextAlign.start,
    tooltipBackgroundColor: AppColors.secondary,
    textColor: Colors.white,
    tooltipBorderRadius: BorderRadius.circular(16),
    overlayColor: AppColors.secondary,
    overlayOpacity: 0.78,
    showArrow: true,
    targetPadding: const EdgeInsets.all(6),
    targetShapeBorder:
        step?.targetShape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
    tooltipPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    enableAutoScroll: step?.enableAutoScroll ?? false,
    tooltipActionConfig: const TooltipActionConfig(
      alignment: MainAxisAlignment.spaceBetween,
      actionGap: 10,
      position: TooltipActionPosition.inside,
      gapBetweenContentAndAction: 16,
    ),
    tooltipActions: step == null ? null : _buildActions(step),
    child: child,
  );
}

/// Builds the Indonesian action buttons (Kembali / Lewati / Lanjut / Selesai)
/// for [step]. The tour is driven by the default showcase sequencing, so each
/// button just forwards to the corresponding `ShowcaseView` action.
List<TooltipActionButton> _buildActions(FeatureTourStep step) {
  final index = FeatureTourSteps.all.indexOf(step);
  final isFirst = index == 0;
  final isLast = index == FeatureTourSteps.all.length - 1;

  ShowcaseView view() => ShowcaseView.getNamed(FeatureTourController.scope);

  return [
    if (!isFirst)
      TooltipActionButton(
        type: TooltipDefaultActionType.previous,
        name: 'Kembali',
        onTap: () => view().previous(),
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        textStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        leadIcon: const ActionButtonIcon(
          icon: Icon(Icons.arrow_back, size: 16, color: Colors.white),
        ),
      ),
    TooltipActionButton(
      type: TooltipDefaultActionType.skip,
      name: 'Lewati',
      onTap: () => view().dismiss(),
      backgroundColor: Colors.transparent,
      textStyle: TextStyle(
        color: Colors.white.withValues(alpha: 0.75),
        fontWeight: FontWeight.w600,
      ),
    ),
    TooltipActionButton(
      type: TooltipDefaultActionType.next,
      name: isLast ? 'Selesai' : 'Lanjut',
      onTap: () => view().next(),
      backgroundColor: AppColors.primary,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      tailIcon: ActionButtonIcon(
        icon: Icon(
          isLast ? Icons.check : Icons.arrow_forward,
          size: 16,
          color: Colors.white,
        ),
      ),
    ),
  ];
}
