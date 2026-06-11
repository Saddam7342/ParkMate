import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Centralized haptics — the design pairs nearly every interaction
/// with a tap pattern (nav switch, orb save, timer warning).
/// Keeping it in one service makes patterns consistent and lets a
/// future setting disable them globally.
class HapticService extends GetxService {
  void tap() => HapticFeedback.selectionClick();
  void light() => HapticFeedback.lightImpact();
  void success() => HapticFeedback.mediumImpact();
  void warning() => HapticFeedback.heavyImpact();
}
