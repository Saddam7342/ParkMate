import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';

/// The foundational frosted-glass primitive of the ParkMate design
/// system. Everything translucent — cards, chips, buttons, nav bar,
/// sheets — is built on top of this.
///
/// It composes the four ingredients of the design's "liquid glass":
///   1. a translucent fill (or [gradient]) over the dark canvas,
///   2. a 1px stroke,
///   3. a backdrop [blur] (the frosted effect), and
///   4. optional [sheen] + [innerHighlight] edge lighting.
///
/// When [onTap] is provided the container springs to [pressedScale]
/// on press, matching the design's tactile feedback.
///
/// This widget is deliberately unopinionated — for a ready-to-use
/// card prefer [LiquidGlassCard], which sets sensible defaults.
class GlassContainer extends StatefulWidget {
  const GlassContainer({
    super.key,
    this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.blur = AppGlass.blurHeavy,
    this.fillColor = AppColors.glass,
    this.gradient,
    this.strokeColor = AppColors.stroke,
    this.strokeWidth = 1,
    this.borderRadius = AppRadius.rLg,
    this.shadows = AppShadows.soft,
    this.sheen = false,
    this.innerHighlight = false,
    this.onTap,
    this.pressedScale = 0.975,
  });

  /// Content laid over the glass. The container sizes to this unless
  /// [width] / [height] are given.
  final Widget? child;

  /// Inner padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Outer margin (sits outside the shadow).
  final EdgeInsetsGeometry? margin;

  final double? width;
  final double? height;

  /// Alignment of [child] within the container.
  final AlignmentGeometry? alignment;

  /// Backdrop blur sigma — use [AppGlass.blurHeavy] / [AppGlass.blurLight].
  final double blur;

  /// Solid translucent fill. Ignored when [gradient] is set.
  final Color fillColor;

  /// Optional gradient fill (e.g. tinted icon tiles).
  final Gradient? gradient;

  final Color strokeColor;
  final double strokeWidth;
  final BorderRadius borderRadius;

  /// Drop shadow/glow stack. Pass `const []` for no shadow.
  final List<BoxShadow> shadows;

  /// Diagonal top-left sheen overlay (`.card::before` in the design).
  final bool sheen;

  /// 1px top inner-highlight line that sells the glass edge.
  final bool innerHighlight;

  /// Makes the container a button with a spring press-scale.
  final VoidCallback? onTap;

  /// Scale applied while pressed (only used when [onTap] != null).
  final double pressedScale;

  @override
  State<GlassContainer> createState() => _GlassContainerState();
}

class _GlassContainerState extends State<GlassContainer> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child ?? const SizedBox.shrink();
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    final stack = Stack(
      alignment: widget.alignment ?? Alignment.topLeft,
      children: [
        if (widget.sheen)
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppGlass.sheen),
              ),
            ),
          ),
        if (widget.innerHighlight)
          Positioned(
            top: 0,
            left: widget.borderRadius.topLeft.x,
            right: widget.borderRadius.topRight.x,
            child: const IgnorePointer(
              child: SizedBox(
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppGlass.innerHighlight),
                ),
              ),
            ),
          ),
        content,
      ],
    );

    final glass = ClipRRect(
      borderRadius: widget.borderRadius,
      child: BackdropFilter(
        filter: AppGlass.blurFilter(widget.blur),
        child: Container(
          width: widget.width,
          height: widget.height,
          alignment: widget.alignment,
          decoration: BoxDecoration(
            color: widget.gradient == null ? widget.fillColor : null,
            gradient: widget.gradient,
            border: Border.all(
              color: widget.strokeColor,
              width: widget.strokeWidth,
            ),
            borderRadius: widget.borderRadius,
          ),
          child: stack,
        ),
      ),
    );

    Widget result = Container(
      margin: widget.margin,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: widget.shadows,
      ),
      child: glass,
    );

    if (widget.onTap != null) {
      result = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? widget.pressedScale : 1,
          duration: AppAnimations.press,
          curve: AppAnimations.spring,
          child: result,
        ),
      );
    }

    return result;
  }
}
