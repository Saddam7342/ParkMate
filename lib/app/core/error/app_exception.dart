/// Typed application errors surfaced by the services and repositories.
///
/// Every failure that can reach a controller is one of these, so the UI
/// can react to a [message] (and optionally branch on the subtype)
/// without ever seeing a raw plugin/platform exception.
sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  /// Human-readable, UI-safe description.
  final String message;

  /// The underlying error, kept for logging.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// A required permission was denied.
class PermissionDeniedException extends AppException {
  const PermissionDeniedException(super.message, [super.cause]);
}

/// Location services (GPS) are turned off on the device.
class LocationDisabledException extends AppException {
  const LocationDisabledException([
    super.message = 'Location is turned off. Enable GPS to continue.',
    super.cause,
  ]);
}

/// A location fix could not be obtained.
class LocationException extends AppException {
  const LocationException(super.message, [super.cause]);
}

/// Reading or writing local storage failed.
class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

/// Scheduling or showing a notification failed.
class NotificationException extends AppException {
  const NotificationException(super.message, [super.cause]);
}

/// Capturing a photo failed.
class CameraException extends AppException {
  const CameraException(super.message, [super.cause]);
}

/// Recording or playing audio failed.
class AudioException extends AppException {
  const AudioException(super.message, [super.cause]);
}

/// Launching an external maps app failed.
class MapsException extends AppException {
  const MapsException(super.message, [super.cause]);
}

/// Expected data was not present (e.g. no saved parking spot).
class NotFoundException extends AppException {
  const NotFoundException(super.message, [super.cause]);
}

/// A catch-all for anything unforeseen.
class UnexpectedException extends AppException {
  const UnexpectedException([
    super.message = 'Something went wrong. Please try again.',
    super.cause,
  ]);
}
