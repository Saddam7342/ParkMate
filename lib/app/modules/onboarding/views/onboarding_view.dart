import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/app_animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/onboarding_controller.dart';

/// First-launch onboarding: a single mascot Beacon *travels* across three
/// storytelling screens (panic → relief → confidence), recolouring and
/// repositioning as the pages turn. Text lives in the PageView; the
/// mascot, skip and CTA float above it.
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    const pages = OnboardingController.pages;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              PageView.builder(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                itemCount: pages.length,
                itemBuilder: (_, i) => _PageText(page: pages[i]),
              ),
              _TravelingMascot(controller: controller),
              Positioned(
                top: 4,
                right: 8,
                child: Obx(
                  () => AnimatedOpacity(
                    duration: AppAnimations.fast,
                    opacity: controller.isLast ? 0 : 1,
                    child: IgnorePointer(
                      ignoring: controller.isLast,
                      child: TextButton(
                        onPressed: controller.finish,
                        child: Text(
                          'Skip',
                          style: AppTextStyles.button
                              .copyWith(color: AppColors.textTertiary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    0,
                    AppSpacing.screenH,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(() => _Dots(
                            count: pages.length,
                            active: controller.index.value,
                          )),
                      const SizedBox(height: AppSpacing.md),
                      Obx(() => PrimaryButton(
                            label: controller.isLast
                                ? 'Find my first spot'
                                : 'Continue',
                            icon: controller.isLast ? Icons.near_me : null,
                            onPressed: controller.next,
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lower-half copy for one page (mascot occupies the upper half via the
/// floating overlay, so the text starts below centre).
class _PageText extends StatelessWidget {
  const _PageText({required this.page});

  final OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 7),
          Text(page.title, style: AppTextStyles.h1),
          const SizedBox(height: AppSpacing.sm),
          Text(
            page.body,
            style: AppTextStyles.bodySm
                .copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
          const Spacer(flex: 4),
        ],
      ),
    );
  }
}

/// The single mascot that travels across all three pages, driven by the
/// [PageController] offset (position + colour) and an ambient controller
/// (orbit + breathe + page-one wobble).
class _TravelingMascot extends StatefulWidget {
  const _TravelingMascot({required this.controller});

  final OnboardingController controller;

  @override
  State<_TravelingMascot> createState() => _TravelingMascotState();
}

class _TravelingMascotState extends State<_TravelingMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient =
        AnimationController(vsync: this, duration: const Duration(seconds: 12));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  double _stops(double p, List<double> s) {
    final x = p.clamp(0.0, (s.length - 1).toDouble());
    final i = x.floor();
    if (i >= s.length - 1) return s.last;
    return s[i] + (s[i + 1] - s[i]) * (x - i);
  }

  @override
  Widget build(BuildContext context) {
    final pc = widget.controller.pageController;
    return AnimatedBuilder(
      animation: Listenable.merge([_ambient, pc]),
      builder: (context, _) {
        final p = (pc.hasClients ? (pc.page ?? 0) : 0.0).clamp(0.0, 2.0);
        final phase = _ambient.value * 2 * math.pi;
        final spin = phase;
        final breathe = 0.96 + 0.08 * (0.5 + 0.5 * math.sin(phase));
        final distress = (1 - p).clamp(0.0, 1.0); // red on page one

        final arcA = <Color>[
          Color.lerp(const Color(0xFF5E96FF), const Color(0xFFFF5C7A), distress)!,
          Color.lerp(const Color(0xFF3F7BF0), const Color(0xFFE24B6E), distress)!,
        ];
        final arcB = <Color>[
          Color.lerp(const Color(0xFF00F5FF), const Color(0xFFFF8FA8), distress)!,
          Color.lerp(const Color(0xFF2FC6E8), const Color(0xFFE24B6E), distress)!,
        ];
        final node =
            Color.lerp(const Color(0xFF00F5FF), const Color(0xFFFF5C7A), distress)!;

        final ax = _stops(p, [0.0, 0.0, 0.42]);
        final ay = _stops(p, [-0.16, -0.22, -0.42]);
        final scale = _stops(p, [1.18, 1.06, 0.78]);
        final wobble = distress * 0.05 * math.sin(phase * 3);

        return Align(
          alignment: Alignment(ax, ay),
          child: Transform.rotate(
            angle: wobble,
            child: Transform.scale(
              scale: scale,
              child: SizedBox(
                width: 168,
                height: 168,
                child: CustomPaint(
                  painter: BeaconPainter(
                    spin: spin,
                    nodeScale: breathe,
                    arcA: arcA,
                    arcB: arcB,
                    node: node,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pill progress indicator — the active dot stretches.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: AppAnimations.fast,
            curve: AppAnimations.ease,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == active ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == active ? AppColors.accent : AppColors.glass3,
              borderRadius: AppRadius.rFull,
            ),
          ),
      ],
    );
  }
}
