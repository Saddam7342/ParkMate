import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';

/// ParkMate's signature call-to-action — the luminous orb (the "I've
/// Parked" button on Home). It is intentionally the most alive
/// element in the app:
///
///   * **Idle float** — a gentle vertical bob.
///   * **Radar rings** — optional expanding sonar circles.
///   * **Press** — squashes inward on tap-down.
///   * **Save burst** — on release it pops and emits a ripple, then
///     fires [onTap].
///
/// All ambient motion stops when the platform requests reduced
/// motion. Nothing here is screen-specific: [label], [icon], [size],
/// [gradient] and [showRadar] are all configurable, so the same orb
/// can mean "save", "scan", "start", etc.
class GlowingOrbButton extends StatefulWidget {
  const GlowingOrbButton({
    super.key,
    required this.onTap,
    this.label,
    this.icon,
    this.size = AppSpacing.orb,
    this.gradient = AppGradients.orb,
    this.glow = AppShadows.orb,
    this.showRadar = true,
    this.rippleColor = AppColors.success,
  });

  /// Fired after the save-burst animation completes.
  final VoidCallback onTap;

  /// Optional caption rendered under the icon (e.g. "I've Parked").
  final String? label;

  /// Optional glyph rendered above the label.
  final Widget? icon;

  /// Orb diameter.
  final double size;

  final Gradient gradient;
  final List<BoxShadow> glow;

  /// Expanding radar rings behind the orb.
  final bool showRadar;

  /// Colour of the ripple emitted on save.
  final Color rippleColor;

  @override
  State<GlowingOrbButton> createState() => _GlowingOrbButtonState();
}

class _GlowingOrbButtonState extends State<GlowingOrbButton>
    with TickerProviderStateMixin {
  late final AnimationController _float;
  late final AnimationController _radar;
  late final AnimationController _ripple;
  late final AnimationController _save;

  bool _pressed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: AppAnimations.orbFloat,
    );
    _radar = AnimationController(
      vsync: this,
      duration: AppAnimations.radar,
    );
    _ripple = AnimationController(
      vsync: this,
      duration: AppAnimations.orbSave,
    );
    _save = AnimationController(
      vsync: this,
      duration: AppAnimations.orbSave,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _float.stop();
      _radar.stop();
    } else {
      if (!_float.isAnimating) _float.repeat(reverse: true);
      if (widget.showRadar && !_radar.isAnimating) _radar.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _radar.dispose();
    _ripple.dispose();
    _save.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_busy) return;
    _busy = true;
    setState(() => _pressed = false);
    _ripple.forward(from: 0);
    await _save.forward(from: 0);
    _save.reset();
    _busy = false;
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;

    return SizedBox(
      width: s * 2.2,
      height: s * 1.5,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (widget.showRadar)
            AnimatedBuilder(
              animation: _radar,
              builder: (_, __) => CustomPaint(
                size: Size.square(s * 2),
                painter: _RadarPainter(_radar.value),
              ),
            ),
          AnimatedBuilder(
            animation: _ripple,
            builder: (_, __) {
              if (_ripple.isDismissed) return const SizedBox.shrink();
              final t = AppAnimations.ease.transform(_ripple.value);
              return Container(
                width: s + (s * 1.5) * t,
                height: s + (s * 1.5) * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.rippleColor.withValues(alpha: 1 - t),
                    width: 2,
                  ),
                ),
              );
            },
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => _handleTap(),
            onTapCancel: () => setState(() => _pressed = false),
            child: AnimatedBuilder(
              animation: Listenable.merge([_float, _save]),
              builder: (_, child) {
                final floatY = math.sin(_float.value * math.pi * 2) * 5;
                final saveScale = _saveScale(_save.value);
                final scale = (_pressed ? 0.93 : 1.0) * saveScale;
                return Transform.translate(
                  offset: Offset(0, floatY),
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: _orbBody(s),
            ),
          ),
        ],
      ),
    );
  }

  /// Squash-and-pop curve: 1 → 0.82 → 1.12 → 1 across the save anim.
  double _saveScale(double t) {
    if (t == 0) return 1;
    if (t < 0.35) return 1 - (0.18 * (t / 0.35));
    if (t < 0.70) return 0.82 + (0.30 * ((t - 0.35) / 0.35));
    return 1.12 - (0.12 * ((t - 0.70) / 0.30));
  }

  Widget _orbBody(double s) {
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: widget.gradient,
        border: Border.all(color: const Color(0x73AACDFF)),
        boxShadow: widget.glow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) widget.icon!,
          if (widget.label != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              widget.label!,
              style: AppTextStyles.titleMd.copyWith(
                color: AppColors.onAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Paints up to three staggered expanding rings (sonar sweep).
class _RadarPainter extends CustomPainter {
  _RadarPainter(this.t);

  /// Master progress 0→1 of the radar controller.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final minR = size.width * 0.24;
    final maxR = size.width * 0.5;

    for (var i = 0; i < 3; i++) {
      final phase = (t + i / 3) % 1.0;
      final eased = AppAnimations.ease.transform(phase);
      final radius = minR + (maxR - minR) * eased;
      final opacity = (phase < 0.18 ? phase / 0.18 : 1 - phase).clamp(0.0, 1.0);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.cyan.withValues(alpha: 0.4 * opacity);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) => old.t != t;
}
