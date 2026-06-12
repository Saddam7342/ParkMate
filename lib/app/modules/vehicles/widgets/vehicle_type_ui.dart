import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';

/// Presentation mapping for the domain [VehicleType] — keeps icon and
/// accent colour out of the data layer.
extension VehicleTypeUi on VehicleType {
  IconData get icon => switch (this) {
        VehicleType.car => Icons.directions_car_rounded,
        VehicleType.bike => Icons.two_wheeler_rounded,
        VehicleType.bicycle => Icons.pedal_bike_rounded,
      };

  Color get color => switch (this) {
        VehicleType.car => AppColors.accentLight,
        VehicleType.bike => AppColors.textLink,
        VehicleType.bicycle => AppColors.successLight,
      };
}
