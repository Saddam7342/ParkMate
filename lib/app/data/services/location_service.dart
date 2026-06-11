import 'package:get/get.dart';

/// GPS + compass boundary used by Home (save spot) and Find Vehicle
/// (live distance, bearing, heading).
///
/// Registered in InitialBinding; controllers subscribe to its
/// streams instead of talking to platform plugins directly.
class LocationService extends GetxService {
  // Exposed later: Stream<Position> position$, Stream<double> heading$,
  // Future<Position> current(), distance/bearing helpers.
}
