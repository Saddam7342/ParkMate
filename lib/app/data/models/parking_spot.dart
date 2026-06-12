/// A saved parking location with its captured context (GPS, optional
/// floor/slot, photo and voice note) and meter timing.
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
    this.photoPath,
    this.voiceNotePath,
    this.voiceDurationSeconds = 0,
    this.expiresAt,
    this.vehicleId,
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

  final String? photoPath;
  final String? voiceNotePath;
  final int voiceDurationSeconds;

  /// When the meter / parking permit runs out, if known.
  final DateTime? expiresAt;

  /// The vehicle parked here, if assigned.
  final String? vehicleId;

  bool get hasPhoto => photoPath != null && photoPath!.isNotEmpty;
  bool get hasVoiceNote => voiceNotePath != null && voiceNotePath!.isNotEmpty;

  ParkingSpot copyWith({
    String? placeName,
    String? address,
    String? floor,
    String? slot,
    String? note,
    String? photoPath,
    String? voiceNotePath,
    int? voiceDurationSeconds,
    DateTime? expiresAt,
    String? vehicleId,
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
      photoPath: photoPath ?? this.photoPath,
      voiceNotePath: voiceNotePath ?? this.voiceNotePath,
      voiceDurationSeconds: voiceDurationSeconds ?? this.voiceDurationSeconds,
      expiresAt: expiresAt ?? this.expiresAt,
      vehicleId: vehicleId ?? this.vehicleId,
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
        'photoPath': photoPath,
        'voiceNotePath': voiceNotePath,
        'voiceDurationSeconds': voiceDurationSeconds,
        'expiresAt': expiresAt?.toIso8601String(),
        'vehicleId': vehicleId,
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
        photoPath: json['photoPath'] as String?,
        voiceNotePath: json['voiceNotePath'] as String?,
        voiceDurationSeconds: (json['voiceDurationSeconds'] as num?)?.toInt() ?? 0,
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.parse(json['expiresAt'] as String),
        vehicleId: json['vehicleId'] as String?,
      );
}
