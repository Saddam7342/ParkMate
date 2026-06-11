import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';

/// Smoothly tweens a numeric display from its previous value to a new
/// one whenever [value] changes — used for live distances, timers and
/// stat readouts so digits glide instead of snapping.
///
/// Uses tabular figures so the text width stays stable as digits
/// change. Fully generic: supply a [formatter] for decimals, units or
/// thousands separators.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.formatter,
    this.prefix,
    this.suffix,
    this.duration = AppAnimations.medium,
    this.curve = AppAnimations.ease,
    this.textAlign,
  });

  /// Target value. Animation runs from the previously rendered value.
  final num value;

  /// Base text style (defaults to the large widget numeral style).
  final TextStyle? style;

  /// Formats the interpolated value to a string. Defaults to a
  /// rounded integer.
  final String Function(num value)? formatter;

  /// Optional leading / trailing text rendered inline (e.g. units).
  final String? prefix;
  final String? suffix;

  final Duration duration;
  final Curve curve;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.numeric(style ?? AppTextStyles.h2);
    final format = formatter ?? (v) => v.round().toString();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, v, __) {
        return Text(
          '${prefix ?? ''}${format(v)}${suffix ?? ''}',
          style: base,
          textAlign: textAlign,
        );
      },
    );
  }
}
