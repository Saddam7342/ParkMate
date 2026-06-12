/// Whether a parking session is ongoing or finished.
enum ParkingStatus {
  active,
  completed;

  static ParkingStatus fromName(String? name) => ParkingStatus.values.firstWhere(
        (s) => s.name == name,
        orElse: () => ParkingStatus.active,
      );
}

/// A saved parking location with its meter timing and lifecycle status.
class ParkingSpot {
  const ParkingSpot({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.savedAt,
    this.placeName,
    this.address,
    this.floor,
    this.slot,
    this.note,
    this.expiresAt,
    this.vehicleId,
    this.status = ParkingStatus.active,
    this.completedAt,
  });

  final String id;
  final double latitude;
  final double longitude;
  final DateTime savedAt;

  final String? placeName;
  final String? address;
  final String? floor;
  final String? slot;
  final String? note;

  /// When the meter / parking permit runs out, if known.
  final DateTime? expiresAt;

  /// The vehicle parked here, if assigned.
  final String? vehicleId;

  /// Lifecycle: active while parked, completed once the user returns.
  final ParkingStatus status;

  /// When the session was completed (the user found the vehicle).
  final DateTime? completedAt;

  bool get isActive => status == ParkingStatus.active;

  ParkingSpot copyWith({
    String? placeName,
    String? address,
    String? floor,
    String? slot,
    String? note,
    DateTime? expiresAt,
    String? vehicleId,
    ParkingStatus? status,
    DateTime? completedAt,
  }) {
    return ParkingSpot(
      id: id,
      latitude: latitude,
      longitude: longitude,
      savedAt: savedAt,
      placeName: placeName ?? this.placeName,
      address: address ?? this.address,
      floor: floor ?? this.floor,
      slot: slot ?? this.slot,
      note: note ?? this.note,
      expiresAt: expiresAt ?? this.expiresAt,
      vehicleId: vehicleId ?? this.vehicleId,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'latitude': latitude,
        'longitude': longitude,
        'savedAt': savedAt.toIso8601String(),
        'placeName': placeName,
        'address': address,
        'floor': floor,
        'slot': slot,
        'note': note,
        'expiresAt': expiresAt?.toIso8601String(),
        'vehicleId': vehicleId,
        'status': status.name,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory ParkingSpot.fromJson(Map<String, dynamic> json) => ParkingSpot(
        id: json['id'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        savedAt: DateTime.parse(json['savedAt'] as String),
        placeName: json['placeName'] as String?,
        address: json['address'] as String?,
        floor: json['floor'] as String?,
        slot: json['slot'] as String?,
        note: json['note'] as String?,
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.parse(json['expiresAt'] as String),
        vehicleId: json['vehicleId'] as String?,
        status: ParkingStatus.fromName(json['status'] as String?),
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String),
      );
}
