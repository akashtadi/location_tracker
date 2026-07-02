/// Plain data model for a single recorded GPS fix. No Flutter/SQLite
/// imports here on purpose — a model should only describe data, not know
/// how it's persisted or displayed.
class LocationRecord {
  const LocationRecord({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.accuracy,
  });

  final int? id;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'accuracy': accuracy,
    };
  }

  factory LocationRecord.fromMap(Map<String, Object?> map) {
    return LocationRecord(
      id: map['id'] as int?,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      timestamp: DateTime.parse(map['timestamp'] as String),
      accuracy: map['accuracy'] as double,
    );
  }
}
