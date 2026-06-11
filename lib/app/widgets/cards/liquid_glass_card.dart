import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'glass_container.dart';

/// The default content card of ParkMate — an opinionated
/// [GlassContainer] with the design's signature edge lighting
/// (diagonal sheen + top inner-highlight), soft shadow, large radius
/// and standard card padding.
///
/// Reach for this for any grouped content block. Drop down to
/// [GlassContainer] only when you need a non-standard surface
/// (different blur, gradient fill, no sheen, custom shadow).
///
/// Set [onTap] to make it a pressable "lift" card (the design's
/// `.card.lift` interaction).
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.card,
    this.margin,
    this.width,
    this.height,
    this.borderRadius = AppRadius.rLg,
    this.fillColor = AppColors.glass,
    this.gradient,
    this.strokeColor = AppColors.stroke,
    this.shadows = AppShadows.soft,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  /// Solid translucent fill. Ignored when [gradient] is set.
  final Color fillColor;

  /// Optional gradient fill (e.g. the highlighted "Pro" card).
  final Gradient? gradient;

  final Color strokeColor;

  /// Drop shadow stack. Pass `const []` to flatten.
  final List<BoxShadow> shadows;

  /// When set, the card becomes a pressable lift button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      onTap: onTap,
      padding: padding,
      margin: margin,
      width: width,
      height: height,
      borderRadius: borderRadius,
      fillColor: fillColor,
      gradient: gradient,
      strokeColor: strokeColor,
      shadows: shadows,
      sheen: true,
      innerHighlight: true,
      child: child,
    );
  }
}
