import 'package:get/get.dart';

/// View-model for the Parking Saved confirmation screen.
///
/// Mock presentation data only — no audio playback, no persistence, no
/// routing logic. The voice-note play state is pure UI feedback.
class ParkingSavedController extends GetxController {
  // ─────────────────────────── Hero copy ─────────────────────────
  final String successTitle = 'Parking location secured';
  final String successMessage =
      "Your spot is pinned. Wander freely — we'll bring you back.";

  // ─────────────────────────── Location ──────────────────────────
  final String placeName = 'Centaurus Mall — Parking Wing B';
  final String address =
      'Jinnah Avenue, F-8, Islamabad · 33.7077° N, 73.0501° E';

  // ─────────────────────────── Slot meta ─────────────────────────
  final String savedAt = '6:48 PM';
  final String floor = 'Level 2';
  final String slot = 'B-42';

  // ───────────────────────────── Photo ───────────────────────────
  final String photoLevel = 'LEVEL 2';
  final String photoSlot = 'B-42';

  // ─────────────────────────── Voice note ────────────────────────
  final String voiceDuration = '0:07';

  /// Pure UI state: whether the (mock) voice note is "playing".
  final RxBool isPlaying = false.obs;

  void togglePlay() => isPlaying.toggle();

  // ───────────────────── Interaction stubs (no-op) ───────────────
  void onTakeMeBack() {}
  void onDone() {}
}
