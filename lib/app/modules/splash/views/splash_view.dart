import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/app_animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/splash_controller.dart';

/// Animated brand splash (~2.6s): the Beacon ignites, sweeps its arcs
/// into orbit (search), pulses (remember), pings once (locate), then
/// composes into the wordmark (ready) before handing off.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2600));
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (!mounted) return;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _c.value = 1;
      await Future<void>.delayed(const Duration(milliseconds: 650));
    } else {
      await _c.forward();
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    _proceed();
  }

  void _proceed() {
    if (_done) return;
    _done = true;
    Get.find<SplashController>().proceed();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _seg(double t, double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        showBlobs: false,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final sweep = AppAnimations.ease.transform(_seg(t, 0.14, 0.46));
              final grow = AppAnimations.ease.transform(_seg(t, 0.05, 0.40));
              final pulse = _seg(t, 0.46, 0.64);
              final ring = _seg(t, 0.56, 0.82);
              final word = AppAnimations.ease.transform(_seg(t, 0.66, 0.92));
              final nodeScale = grow + 0.30 * math.sin(math.pi * pulse);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.translate(
                    offset: Offset(0, -8 * word),
                    child: SizedBox(
                      width: 156,
                      height: 156,
                      child: CustomPaint(
                        painter: _SplashPainter(
                          sweep: sweep,
                          nodeScale: nodeScale,
                          ring: ring,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Opacity(
                    opacity: word,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - word)),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Park', style: AppTextStyles.h2),
                            TextSpan(
                              text: 'Mate',
                              style: AppTextStyles.h2
                                  .copyWith(color: AppColors.textLink),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Composites the one-shot radar ping behind the live [BeaconPainter].
class _SplashPainter extends CustomPainter {
  _SplashPainter({
    required this.sweep,
    required this.nodeScale,
    required this.ring,
  });

  final double sweep;
  final double nodeScale;
  final double ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    if (ring > 0.001 && ring < 0.999) {
      final rr = size.shortestSide * (0.18 + 0.52 * ring);
      final op = (math.sin(math.pi * ring) * 0.5).clamp(0.0, 1.0);
      canvas.drawCircle(
        c,
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFFE0A94F).withValues(alpha: op),
      );
    }
    BeaconPainter(sweep: sweep, nodeScale: nodeScale).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_SplashPainter o) =>
      o.sweep != sweep || o.nodeScale != nodeScale || o.ring != ring;
}
