import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/error/app_exception.dart';
import 'permission_service.dart';

/// Photo-capture boundary, backed by image_picker.
///
/// Captures from the camera and copies the image into the app's
/// documents directory so the path stays valid (picker temp files can
/// be reclaimed by the OS). Returns the persisted file path, or null if
/// the user cancelled.
class CameraService extends GetxService {
  CameraService(this._permissions);

  final PermissionService _permissions;
  final ImagePicker _picker = ImagePicker();
  static const _uuid = Uuid();

  Future<String?> capturePhoto() async {
    await _permissions.ensureCamera();
    try {
      final shot = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (shot == null) return null;

      final dir = await _mediaDir();
      final dest = '${dir.path}/${_uuid.v4()}.jpg';
      await File(shot.path).copy(dest);
      return dest;
    } on AppException {
      rethrow;
    } catch (e) {
      throw CameraException('Could not capture the photo.', e);
    }
  }

  Future<Directory> _mediaDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/photos');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }
}
