/// The kinds of vehicle ParkMate supports. Domain-only — UI mapping
/// (icon, colour) lives in the Vehicles module as an extension.
enum VehicleType {
  car,
  bike,
  bicycle;

  String get label => switch (this) {
        VehicleType.car => 'Car',
        VehicleType.bike => 'Bike',
        VehicleType.bicycle => 'Bicycle',
      };

  /// Fallback name used when the user leaves the name field empty.
  String get defaultName => 'My $label';

  /// Parses a stored type name, defaulting to [VehicleType.car].
  static VehicleType fromName(String? name) => VehicleType.values.firstWhere(
        (t) => t.name == name,
        orElse: () => VehicleType.car,
      );
}
