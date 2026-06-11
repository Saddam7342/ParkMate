import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../cards/glass_container.dart';

/// A frosted-glass button that "floats" over content — the design's
/// `.iconbtn` (square icon button) and ghost/glass pill controls.
///
/// Two shapes:
///   * [FloatingGlassButton.icon] — a fixed square icon button
///     (default 44px, the minimum tap target) with a tighter
///     press-scale, used for headers and inline actions.
///   * the default constructor — a flexible glass surface wrapping
///     any [child] (icon + label rows, ghost buttons, chips), with
///     configurable padding and radius.
class FloatingGlassButton extends StatelessWidget {
  const FloatingGlassButton({
    super.key,
    required this.child,
    required this.onTap,
    this.padding = AppSpacing.buttonPadding,
    this.borderRadius = AppRadius.rMd,
    this.fillColor = AppColors.glass,
    this.strokeColor = AppColors.stroke,
    this.blur = AppGlass.blurLight,
    this.pressedScale = 0.96,
    this.width,
    this.height,
  }) : _size = null;

  /// Fixed-size square icon button (the design's `.iconbtn`).
  const FloatingGlassButton.icon({
    super.key,
    required this.child,
    required this.onTap,
    double size = AppSpacing.iconButton,
    this.borderRadius = AppRadius.rIconButton,
    this.fillColor = AppColors.glass,
    this.strokeColor = AppColors.stroke,
    this.blur = AppGlass.blurLight,
    this.pressedScale = 0.88,
  })  : _size = size,
        padding = EdgeInsets.zero,
        width = size,
        height = size;

  /// Button content (typically an [Icon] or icon + label [Row]).
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color fillColor;
  final Color strokeColor;
  final double blur;

  /// Scale applied while pressed. Icon buttons press deeper (0.88)
  /// than wide buttons (0.96), matching the design.
  final double pressedScale;

  final double? width;
  final double? height;

  final double? _size;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      onTap: onTap,
      pressedScale: pressedScale,
      padding: padding,
      width: width,
      height: height,
      blur: blur,
      fillColor: fillColor,
      strokeColor: strokeColor,
      borderRadius: borderRadius,
      shadows: const [],
      alignment: _size != null ? Alignment.center : null,
      child: child,
    );
  }
}
