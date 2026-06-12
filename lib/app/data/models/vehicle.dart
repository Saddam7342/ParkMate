import 'vehicle_type.dart';

/// A vehicle in the user's garage.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.type,
    required this.name,
    required this.plate,
    this.isDefault = false,
  });

  final String id;
  final VehicleType type;
  final String name;
  final String plate;
  final bool isDefault;

  /// First word of the name, used in the garage header.
  String get shortName => name.split(' ').first;

  Vehicle copyWith({
    VehicleType? type,
    String? name,
    String? plate,
    bool? isDefault,
  }) {
    return Vehicle(
      id: id,
      type: type ?? this.type,
      name: name ?? this.name,
      plate: plate ?? this.plate,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'name': name,
        'plate': plate,
        'isDefault': isDefault,
      };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: json['id'] as String,
        type: VehicleType.fromName(json['type'] as String?),
        name: json['name'] as String? ?? 'My Car',
        plate: json['plate'] as String? ?? 'Unregistered',
        isDefault: json['isDefault'] as bool? ?? false,
      );
}
