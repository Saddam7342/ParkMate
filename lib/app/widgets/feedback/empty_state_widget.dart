import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';

/// A centred placeholder shown when a list or screen has no content
/// (`.empty`): a softly floating illustration over a title, a message
/// and an optional call-to-action.
///
/// Generic by design — pass any [illustration] widget (an [Icon], an
/// SVG, a custom graphic) plus copy. The float animation respects
/// reduced-motion.
class EmptyStateWidget extends StatefulWidget {
  const EmptyStateWidget({
    super.key,
    required this.title,
    this.message,
    this.illustration,
    this.icon,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.xxl,
      AppSpacing.xxxl,
      AppSpacing.xxl,
      AppSpacing.xxl,
    ),
    this.animate = true,
  }) : assert(
          illustration == null || icon == null,
          'Provide either an illustration or an icon, not both.',
        );

  final String title;
  final String? message;

  /// Custom graphic shown above the title.
  final Widget? illustration;

  /// Convenience: render a glyph instead of a full [illustration].
  final IconData? icon;

  /// Optional CTA (e.g. a [FloatingGlassButton] or primary button).
  final Widget? action;

  final EdgeInsetsGeometry padding;

  /// Gentle vertical float on the illustration.
  final bool animate;

  @override
  State<EmptyStateWidget> createState() => _EmptyStateWidgetState();
}

class _EmptyStateWidgetState extends State<EmptyStateWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(vsync: this, duration: AppAnimations.floaty);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.animate && !reduceMotion) {
      if (!_float.isAnimating) _float.repeat(reverse: true);
    } else {
      _float.stop();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget? art = widget.illustration ??
        (widget.icon != null
            ? Icon(widget.icon, size: 88, color: AppColors.textLink)
            : null);

    if (art != null && widget.animate) {
      art = AnimatedBuilder(
        animation: _float,
        builder: (_, child) {
          final dy = (_float.value - 0.5) * 10;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
        child: art,
      );
    }

    return Padding(
      padding: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[
            art,
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            widget.title,
            style: AppTextStyles.h4,
            textAlign: TextAlign.center,
          ),
          if (widget.message != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.message!,
              style: AppTextStyles.bodySm,
              textAlign: TextAlign.center,
            ),
          ],
          if (widget.action != null) ...[
            const SizedBox(height: AppSpacing.lg),
            widget.action!,
          ],
        ],
      ),
    );
  }
}
