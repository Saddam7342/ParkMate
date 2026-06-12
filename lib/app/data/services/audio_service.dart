import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

import '../../core/error/app_exception.dart';

/// Voice-note boundary: recording (record) and playback (audioplayers).
///
/// Recordings are written into the app's documents directory and the
/// final path is returned from [stopRecording]. Playback exposes a
/// state stream so the UI can reflect play/stop.
class AudioService extends GetxService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  static const _uuid = Uuid();

  /// Whether a recording is currently in progress.
  Future<bool> get isRecording => _recorder.isRecording();

  /// Emits true while audio is playing, false when it stops/completes.
  Stream<bool> get isPlayingStream =>
      _player.onPlayerStateChanged.map((s) => s == PlayerState.playing);

  /// Begins recording to a fresh file. Throws if mic permission is
  /// denied. Returns the destination path.
  Future<String> startRecording() async {
    if (!await _recorder.hasPermission()) {
      throw const PermissionDeniedException(
        'Microphone permission is required to record a voice note.',
      );
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      final path = '${docs.path}/${_uuid.v4()}.m4a';
      await _recorder.start(const RecordConfig(), path: path);
      return path;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AudioException('Could not start recording.', e);
    }
  }

  /// Stops recording and returns the saved file path (or null).
  Future<String?> stopRecording() async {
    try {
      return await _recorder.stop();
    } catch (e) {
      throw AudioException('Could not finish recording.', e);
    }
  }

  Future<void> play(String path) async {
    try {
      await _player.play(DeviceFileSource(path));
    } catch (e) {
      throw AudioException('Could not play the voice note.', e);
    }
  }

  Future<void> stopPlayback() => _player.stop();

  @override
  void onClose() {
    _recorder.dispose();
    _player.dispose();
    super.onClose();
  }
}
