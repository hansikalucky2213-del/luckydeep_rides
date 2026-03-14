import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Location Model - Represents a location/place
class LocationModel {
  final String? id;
  final double latitude;
  final double longitude;
  final String address;
  final String? placeId;
  final String? mainText;
  final String? secondaryText;
  final String? label; // Home, Work, etc.
  final String? icon; // Custom icon for saved places
  final DateTime? savedAt;

  LocationModel({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.placeId,
    this.mainText,
    this.secondaryText,
    this.label,
    this.icon,
    this.savedAt,
  });

  /// Create LocationModel from JSON
  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'],
      latitude: (json['latitude'] ?? json['lat'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? json['lng'] ?? 0).toDouble(),
      address: json['address'] ?? '',
      placeId: json['place_id'],
      mainText: json['main_text'],
      secondaryText: json['secondary_text'],
      label: json['label'],
      icon: json['icon'],
      savedAt: json['saved_at'] != null
          ? DateTime.parse(json['saved_at'])
          : null,
    );
  }

  /// Convert LocationModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'place_id': placeId,
      'main_text': mainText,
      'secondary_text': secondaryText,
      'label': label,
      'icon': icon,
      'saved_at': savedAt?.toIso8601String(),
    };
  }

  /// Create LocationModel from LatLng
  factory LocationModel.fromLatLng(LatLng latLng, {String address = ''}) {
    return LocationModel(
      latitude: latLng.latitude,
      longitude: latLng.longitude,
      address: address,
    );
  }

  /// Convert to LatLng
  LatLng toLatLng() => LatLng(latitude, longitude);

  /// Create a copy with modified fields
  LocationModel copyWith({
    String? id,
    double? latitude,
    double? longitude,
    String? address,
    String? placeId,
    String? mainText,
    String? secondaryText,
    String? label,
    String? icon,
    DateTime? savedAt,
  }) {
    return LocationModel(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      placeId: placeId ?? this.placeId,
      mainText: mainText ?? this.mainText,
      secondaryText: secondaryText ?? this.secondaryText,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  /// Get display name (mainText or address)
  String get displayName => mainText ?? address;

  /// Get short address
  String get shortAddress {
    if (mainText != null && mainText!.isNotEmpty) {
      return mainText!;
    }
    final parts = address.split(',');
    if (parts.length >= 2) {
      return '${parts[0]}, ${parts[1]}';
    }
    return address;
  }

  /// Check if location is valid
  bool get isValid => latitude != 0 && longitude != 0;

  /// Calculate distance to another location (in meters)
  double distanceTo(LocationModel other) {
    // Haversine formula
    const double earthRadius = 6371000; // meters
    final double lat1 = latitude * 3.14159265359 / 180;
    final double lat2 = other.latitude * 3.14159265359 / 180;
    final double dLat = (other.latitude - latitude) * 3.14159265359 / 180;
    final double dLng = (other.longitude - longitude) * 3.14159265359 / 180;

    final double a = (dLat / 2).abs() * (dLat / 2).abs() +
        lat1.abs() * lat2.abs() * (dLng / 2).abs() * (dLng / 2).abs();
    final double c = 2 * a.abs();

    return earthRadius * c;
  }

  /// Create empty location
  factory LocationModel.empty() {
    return LocationModel(
      latitude: 0,
      longitude: 0,
      address: '',
    );
  }

  @override
  String toString() {
    return 'LocationModel(lat: $latitude, lng: $longitude, address: $address)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationModel &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;
}

/// Place Suggestion - For autocomplete results
class PlaceSuggestion {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;
  final double? distanceMeters;

  PlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.mainText,
    this.secondaryText = '',
    this.distanceMeters,
  });

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestion(
      placeId: json['place_id'] ?? '',
      description: json['description'] ?? '',
      mainText: json['main_text'] ?? '',
      secondaryText: json['secondary_text'] ?? '',
      distanceMeters: json['distance']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'place_id': placeId,
      'description': description,
      'main_text': mainText,
      'secondary_text': secondaryText,
      'distance': distanceMeters,
    };
  }

  /// Format distance for display
  String get formattedDistance {
    if (distanceMeters == null) return '';
    if (distanceMeters! < 1000) {
      return '${distanceMeters!.toStringAsFixed(0)} m';
    }
    return '${(distanceMeters! / 1000).toStringAsFixed(1)} km';
  }
}

/// Saved Route - Pickup and Drop pair
class SavedRouteModel {
  final String? id;
  final LocationModel pickup;
  final LocationModel drop;
  final String? title;
  final double distanceMeters;
  final DateTime savedAt;

  SavedRouteModel({
    this.id,
    required this.pickup,
    required this.drop,
    this.title,
    required this.distanceMeters,
    required this.savedAt,
  });

  factory SavedRouteModel.fromJson(Map<String, dynamic> json) {
    return SavedRouteModel(
      id: json['id'],
      pickup: LocationModel(
        latitude: json['pickup_lat']?.toDouble() ?? 0,
        longitude: json['pickup_lng']?.toDouble() ?? 0,
        address: json['pickup_address'] ?? '',
      ),
      drop: LocationModel(
        latitude: json['drop_lat']?.toDouble() ?? 0,
        longitude: json['drop_lng']?.toDouble() ?? 0,
        address: json['drop_address'] ?? '',
      ),
      title: json['title'],
      distanceMeters: json['distance_meters']?.toDouble() ?? 0,
      savedAt: json['saved_at'] != null
          ? DateTime.parse(json['saved_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pickup_lat': pickup.latitude,
      'pickup_lng': pickup.longitude,
      'pickup_address': pickup.address,
      'drop_lat': drop.latitude,
      'drop_lng': drop.longitude,
      'drop_address': drop.address,
      'title': title,
      'distance_meters': distanceMeters,
      'saved_at': savedAt.toIso8601String(),
    };
  }

  /// Get formatted distance
  String get formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.toStringAsFixed(0)} m';
    }
    return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }
}

