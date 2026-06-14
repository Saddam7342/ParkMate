import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/app_animations.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/routes/app_routes.dart';

/// One onboarding screen's copy.
class OnboardingPage {
  const OnboardingPage({required this.title, required this.body});

  final String title;
  final String body;
}

/// First-launch onboarding view-model. Owns the [PageController], the
/// active page index, and the first-launch completion flag.
class OnboardingController extends GetxController {
  final SettingsRepository _settings = Get.find();

  final PageController pageController = PageController();
  final RxInt index = 0.obs;

  static const List<OnboardingPage> pages = [
    OnboardingPage(
      title: 'Where did I leave it this time?',
      body: 'Mega-malls, airport decks, unfamiliar streets — the floor and '
          'aisle never quite stick.',
    ),
    OnboardingPage(
      title: "One tap, and I've got it.",
      body: 'The Beacon quietly pins your exact spot the moment you step '
          'out. No notes, no photos.',
    ),
    OnboardingPage(
      title: 'Just follow the light back.',
      body: 'A live compass and distance guide you straight to your spot — '
          'even underground.',
    ),
  ];

  bool get isLast => index.value >= pages.length - 1;

  void onPageChanged(int i) => index.value = i;

  void next() {
    if (isLast) {
      finish();
      return;
    }
    pageController.nextPage(
      duration: AppAnimations.pageTransition,
      curve: AppAnimations.ease,
    );
  }

  void finish() {
    _settings.onboarded = true;
    Get.offAllNamed<void>(AppRoutes.shell);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
