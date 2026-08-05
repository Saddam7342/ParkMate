import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Emotional state of the [BeaconPainter] / Beacon mascot.
enum BeaconMood { brand, searching, found, resting }

/// The ParkMate **Beacon** — two point-symmetric comet-arcs (blue + cyan)
/// orbiting a luminous central node. The single brand primitive: it draws
/// the logo, the app-icon mark, the splash hero and the live mascot.
///
/// Drive [sweep] 0→1 to draw the arcs on (splash), [spin] for orbit,
/// [nodeScale] for the node's breathe/pulse. Colours come from [mood], or
/// are overridden directly via [arcA]/[arcB]/[node] (used by onboarding to
/// lerp from a distressed red into the brand two-tone).
class BeaconPainter extends CustomPainter {
  BeaconPainter({
    this.sweep = 1,
    this.nodeScale = 1,
    this.spin = 0,
    this.mood = BeaconMood.brand,
    this.showComets = true,
    this.arcA,
    this.arcB,
    this.node,
  });

  /// Arc draw-on progress (0 = nothing, 1 = full arcs).
  final double sweep;

  /// Node radius multiplier (ignite / breathe / lock-on pulse).
  final double nodeScale;

  /// Extra rotation in radians, on top of the base −8° tilt.
  final double spin;

  final BeaconMood mood;

  /// Draw the bright "comet head" at each arc's leading tip.
  final bool showComets;

  /// Optional colour overrides (blue arc / cyan arc / node glow).
  final List<Color>? arcA;
  final List<Color>? arcB;
  final Color? node;

  static const _blue = <Color>[Color(0xFF9DAD6B), Color(0xFF6E7D45)];
  static const _cyan = <Color>[Color(0xFFE0A94F), Color(0xFFD79A46)];
  static const _green = <Color>[Color(0xFF8FBF4F), Color(0xFFB8E084)];
  static const _slate = <Color>[Color(0xFF4A4D3A), Color(0xFF6B6E52)];

  List<Color> get _a =>
      arcA ??
      switch (mood) {
        BeaconMood.found => _green,
        BeaconMood.resting => _slate,
        _ => _blue,
      };

  List<Color> get _b =>
      arcB ??
      switch (mood) {
        BeaconMood.found => _green,
        BeaconMood.resting => _slate,
        _ => _cyan,
      };

  Color get _node =>
      node ??
      switch (mood) {
        BeaconMood.found => const Color(0xFFB8E084),
        BeaconMood.resting => const Color(0xFF6B6E52),
        _ => const Color(0xFFE0A94F),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.33;
    final sw = size.shortestSide * 0.075;
    final rect = Rect.fromCircle(center: c, radius: r);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.14 + spin); // base −8° orbital tilt + live spin
    canvas.translate(-c.dx, -c.dy);
    _arc(canvas, rect, c, r, sw, -140, _a, const Color(0xFFF0EBDA));
    _arc(canvas, rect, c, r, sw, 40, _b, const Color(0xFFF5E9C8));
    canvas.restore();

    final ns = nodeScale.clamp(0.0, 1.6);
    final glowR = r * 0.36 * ns;
    if (glowR > 0.5) {
      canvas.drawCircle(
        c,
        glowR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white,
              Color.lerp(_node, Colors.white, 0.4)!,
              _node.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: c, radius: glowR)),
      );
      canvas.drawCircle(
        c,
        r * 0.12 * ns.clamp(0.0, 1.2),
        Paint()..color = Colors.white,
      );
    }
  }

  void _arc(Canvas canvas, Rect rect, Offset c, double r, double sw,
      double startDeg, List<Color> grad, Color dot) {
    if (sweep <= 0) return;
    final start = startDeg * math.pi / 180;
    final sweepRad = 150 * math.pi / 180 * sweep;
    canvas.drawArc(
      rect,
      start,
      sweepRad,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: grad,
        ).createShader(rect),
    );
    if (showComets && sweep > 0.04) {
      final a = start + sweepRad;
      canvas.drawCircle(
        Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a)),
        sw * 0.62,
        Paint()..color = dot,
      );
    }
  }

  @override
  bool shouldRepaint(BeaconPainter o) =>
      o.sweep != sweep ||
      o.nodeScale != nodeScale ||
      o.spin != spin ||
      o.mood != mood ||
      o.showComets != showComets ||
      o.arcA != arcA ||
      o.arcB != arcB ||
      o.node != node;
}
