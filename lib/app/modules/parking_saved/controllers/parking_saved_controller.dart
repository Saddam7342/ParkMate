import 'dart:async';

import 'package:get/get.dart';

import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/core/utils/formatters.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/services/audio_service.dart';
import 'package:parkmate/app/data/services/camera_service.dart';
import 'package:parkmate/app/data/services/haptic_service.dart';
import 'package:parkmate/app/routes/app_pages.dart';

/// Parking Saved view-model — reads the just-saved [ParkingSpot] from
/// the repository and lets the user attach a photo and a voice note to
/// it (persisted back through the repository).
class ParkingSavedController extends GetxController {
  final ParkingRepository _parking = Get.find();
  final CameraService _camera = Get.find();
  final AudioService _audio = Get.find();
  final HapticService _haptic = Get.find();

  final Rxn<ParkingSpot> spot = Rxn<ParkingSpot>();
  final RxBool isPlaying = false.obs;
  final RxBool isRecording = false.obs;

  StreamSubscription<bool>? _playSub;
  DateTime? _recordStart;

  // Static confirmation copy (not data).
  final String successTitle = 'Parking location secured';
  final String successMessage =
      "Your spot is pinned. Wander freely — we'll bring you back.";

  @override
  void onInit() {
    super.onInit();
    spot.value = _parking.current().valueOrNull;
    _playSub = _audio.isPlayingStream.listen((v) => isPlaying.value = v);
  }

  @override
  void onClose() {
    _playSub?.cancel();
    _audio.stopPlayback();
    super.onClose();
  }

  // ─────────────────────────── Display ───────────────────────────
  bool get hasSpot => spot.value != null;

  String get placeName => spot.value?.displayPlace ?? 'No saved spot';
  String get address => spot.value?.displayAddress ?? '';
  String get savedAt =>
      spot.value == null ? '—' : formatClock(spot.value!.savedAt);
  String get floor => spot.value?.floor ?? '—';
  String get slot => spot.value?.slot ?? '—';

  String get photoLevel => spot.value?.floor ?? 'PARKED';
  String get photoSlot => spot.value?.slot ?? '—';

  bool get hasPhoto => spot.value?.hasPhoto ?? false;
  String? get photoPath => spot.value?.photoPath;

  bool get hasVoice => spot.value?.hasVoiceNote ?? false;

  String get voiceDuration {
    if (isRecording.value) return 'Recording…';
    final s = spot.value;
    if (s != null && s.hasVoiceNote) return formatClip(s.voiceDurationSeconds);
    return 'Tap to record';
  }

  // ─────────────────────── Photo capture ─────────────────────────
  Future<void> capturePhoto() async {
    final s = spot.value;
    if (s == null) return;
    try {
      final path = await _camera.capturePhoto();
      if (path == null) return; // user cancelled
      _haptic.light();
      final updated = s.copyWith(photoPath: path);
      final result = await _parking.save(updated);
      result.when(ok: (saved) => spot.value = saved, err: (e) => _snack(e.message));
    } on AppException catch (e) {
      _snack(e.message);
    }
  }

  // ─────────────────────── Voice note ────────────────────────────
  Future<void> toggleVoice() async {
    final s = spot.value;
    if (s == null) return;

    if (s.hasVoiceNote) {
      // Play / stop the existing note.
      if (isPlaying.value) {
        await _audio.stopPlayback();
      } else {
        try {
          await _audio.play(s.voiceNotePath!);
        } on AppException catch (e) {
          _snack(e.message);
        }
      }
      return;
    }

    // No note yet → record / stop.
    if (isRecording.value) {
      try {
        final path = await _audio.stopRecording();
        final seconds = _recordStart == null
            ? 0
            : DateTime.now().difference(_recordStart!).inSeconds;
        isRecording.value = false;
        _recordStart = null;
        if (path != null) {
          final updated =
              s.copyWith(voiceNotePath: path, voiceDurationSeconds: seconds);
          final result = await _parking.save(updated);
          result.when(
              ok: (saved) => spot.value = saved, err: (e) => _snack(e.message));
        }
      } on AppException catch (e) {
        isRecording.value = false;
        _snack(e.message);
      }
    } else {
      try {
        await _audio.startRecording();
        _recordStart = DateTime.now();
        isRecording.value = true;
        _haptic.light();
      } on AppException catch (e) {
        _snack(e.message);
      }
    }
  }

  // ───────────────────────── Navigation ──────────────────────────
  void onTakeMeBack() => Get.toNamed<void>(AppRoutes.findVehicle);

  void onDone() => Get.back<void>();

  void _snack(String message) =>
      Get.snackbar('ParkMate', message, snackPosition: SnackPosition.BOTTOM);
}
