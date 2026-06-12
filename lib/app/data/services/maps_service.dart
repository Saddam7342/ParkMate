import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/error/app_exception.dart';

/// External-maps hand-off, backed by url_launcher.
///
/// Deep-links to Google Maps, Apple Maps or a generic walking route.
/// No embedded map / API key — the app guides with its own compass and
/// only hands off when the user explicitly asks.
class MapsService extends GetxService {
  Future<void> openGoogleMaps(double lat, double lng) {
    return _launch(Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=$lat,$lng',
    ));
  }

  Future<void> openWalkingRoute(double lat, double lng) {
    return _launch(Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=$lat,$lng&travelmode=walking',
    ));
  }

  Future<void> openAppleMaps(double lat, double lng) {
    return _launch(Uri.parse('https://maps.apple.com/?daddr=$lat,$lng&dirflg=w'));
  }

  Future<void> _launch(Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        throw const MapsException('Could not open a maps app.');
      }
    } on AppException {
      rethrow;
    } catch (e) {
      throw MapsException('Could not open a maps app.', e);
    }
  }
}
