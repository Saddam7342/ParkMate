import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';

/// The living canvas behind every ParkMate screen: a deep radial
/// gradient with optional slow-drifting colour blobs that give the UI
/// its sense of depth and life.
///
/// Wrap a screen body in this (typically as the [Scaffold] background
/// or the bottom of a [Stack]). Blobs are decorative and pause under
/// reduced-motion. Nothing here is screen-specific.
class GradientBackground extends StatefulWidget {
  const GradientBackground({
    super.key,
    this.child,
    this.gradient = AppGradients.background,
    this.showBlobs = true,
  });

  /// Foreground content painted over the background.
  final Widget? child;

  /// Base canvas gradient.
  final Gradient gradient;

  /// Render the drifting ambient blobs.
  final bool showBlobs;

  @override
  State<GradientBackground> createState() => _GradientBackgroundState();
}

class _GradientBackgroundState extends State<GradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;

  // Static descriptors for the ambient blobs (relative positions).
  static const _blobs = <_Blob>[
    _Blob(Alignment(-0.9, -0.95), 340, AppColors.accent, 0.0),
    _Blob(Alignment(1.2, -0.2), 300, AppColors.cyan, 0.25),
    _Blob(Alignment(-0.8, 1.1), 380, AppColors.violetDeep, 0.5),
    _Blob(Alignment(0.1, 0.4), 180, AppColors.success, 0.75),
  ];

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: AppAnimations.blobDrift2,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: widget.gradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.showBlobs)
            ClipRect(
              child: AnimatedBuilder(
                animation: _drift,
                builder: (_, __) => Stack(
                  children: [
                    for (final b in _blobs) _buildBlob(b),
                  ],
                ),
              ),
            ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }

  Widget _buildBlob(_Blob b) {
    final phase = (_drift.value + b.phase) % 1.0;
    final eased = AppAnimations.ambient.transform(phase);
    final dx = (eased - 0.5) * 48;
    final dy = (eased - 0.5) * 40;
    return Align(
      alignment: b.alignment,
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: IgnorePointer(
          child: Container(
            width: b.size,
            height: b.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  b.color.withValues(alpha: 0.45),
                  b.color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Immutable descriptor for an ambient background blob.
class _Blob {
  const _Blob(this.alignment, this.size, this.color, this.phase);

  final Alignment alignment;
  final double size;
  final Color color;

  /// Drift offset 0–1 so blobs don't move in lockstep.
  final double phase;
}
