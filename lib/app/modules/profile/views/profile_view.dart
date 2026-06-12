import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/profile_controller.dart';
import '../widgets/widgets.dart';

/// Profile screen — identity, the Pro upsell, and grouped settings for
/// notifications, parking preferences and about.
class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.md,
              AppSpacing.screenH,
              AppSpacing.screenBottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileHeader(
                  initial: controller.initial,
                  name: controller.name,
                  email: controller.email,
                  spotsSaved: controller.spotsSaved,
                ),
                FadeInAnimation(
                  child: SubscriptionCard(
                    tag: controller.proTag,
                    title: controller.proTitle,
                    body: controller.proBody,
                    cta: controller.proCta,
                    onPressed: controller.onTryPro,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg - 2),
                Obx(() => _notifications()),
                const SizedBox(height: AppSpacing.lg - 2),
                Obx(() => _preferences()),
                const SizedBox(height: AppSpacing.lg - 2),
                _about(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _notifications() {
    return NotificationSection(
      items: [
        (
          icon: Icons.notifications_outlined,
          color: AppColors.textLink,
          label: 'Expiry reminders',
          sub: '15 min before your meter runs out',
          value: controller.expiryReminders.value,
          onChanged: controller.setExpiryReminders,
        ),
        (
          icon: Icons.schedule_rounded,
          color: AppColors.successLight,
          label: 'Smart parking detection',
          sub: 'Suggest saving when you stop driving',
          value: controller.smartDetection.value,
          onChanged: controller.setSmartDetection,
        ),
        (
          icon: Icons.wb_sunny_outlined,
          color: AppColors.sunny,
          label: 'Street-cleaning alerts',
          sub: 'Weekly schedule for saved streets',
          value: controller.streetCleaning.value,
          onChanged: controller.setStreetCleaning,
        ),
      ],
    );
  }

  Widget _preferences() {
    return PreferencesCard(
      items: [
        (
          icon: Icons.near_me,
          color: AppColors.textLink,
          label: 'Default navigation',
          value: controller.defaultNavigation.value,
          onTap: controller.onDefaultNavigation,
        ),
        (
          icon: Icons.alarm,
          color: AppColors.cyan,
          label: 'Reminder lead time',
          value: controller.reminderLeadLabel,
          onTap: controller.onReminderLeadTime,
        ),
        (
          icon: Icons.straighten,
          color: AppColors.textLinkSoft,
          label: 'Units',
          value: controller.units.value,
          onTap: controller.onUnits,
        ),
      ],
    );
  }

  Widget _about() {
    return AboutSection(
      footerLine: controller.footerLine,
      items: [
        (
          icon: Icons.check_circle_outline,
          color: AppColors.textLink,
          label: 'Version',
          value: controller.appVersion,
          onTap: controller.onVersion,
        ),
        (
          icon: Icons.shield_outlined,
          color: AppColors.textLink,
          label: 'Privacy & data',
          value: null,
          onTap: controller.onPrivacy,
        ),
        (
          icon: Icons.chat_bubble_outline,
          color: AppColors.textLink,
          label: 'Send feedback',
          value: null,
          onTap: controller.onSendFeedback,
        ),
      ],
    );
  }
}
