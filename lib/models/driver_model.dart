import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Driver Model - Represents a driver in the app
class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String? profileImage;
  final double rating;
  final int totalTrips;
  final String vehicleNumber;
  final String vehicleModel;
  final String vehicleColor;
  final String vehicleType; // Bike, Auto, Sedan, SUV
  final LatLng? currentLocation;
  final bool isOnline;
  final bool isAvailable;
  final bool isVerified;
  final String? licenseNumber;
  final DateTime? joiningDate;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    this.profileImage,
    this.rating = 4.5,
    this.totalTrips = 0,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehicleType,
    this.currentLocation,
    this.isOnline = false,
    this.isAvailable = true,
    this.isVerified = true,
    this.licenseNumber,
    this.joiningDate,
  });

  /// Create DriverModel from JSON
  factory DriverModel.fromJson(Map<String, dynamic> json) {
    LatLng? location;
    if (json['current_location'] != null) {
      location = LatLng(
        json['current_location']['lat']?.toDouble() ?? 0.0,
        json['current_location']['lng']?.toDouble() ?? 0.0,
      );
    }

    return DriverModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      profileImage: json['profile_image'],
      rating: (json['rating'] ?? 4.5).toDouble(),
      totalTrips: json['total_trips'] ?? 0,
      vehicleNumber: json['vehicle_number'] ?? '',
      vehicleModel: json['vehicle_model'] ?? '',
      vehicleColor: json['vehicle_color'] ?? '',
      vehicleType: json['vehicle_type'] ?? 'Sedan',
      currentLocation: location,
      isOnline: json['is_online'] ?? false,
      isAvailable: json['is_available'] ?? true,
      isVerified: json['is_verified'] ?? true,
      licenseNumber: json['license_number'],
      joiningDate: json['joining_date'] != null
          ? DateTime.parse(json['joining_date'])
          : null,
    );
  }

  /// Convert DriverModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'profile_image': profileImage,
      'rating': rating,
      'total_trips': totalTrips,
      'vehicle_number': vehicleNumber,
      'vehicle_model': vehicleModel,
      'vehicle_color': vehicleColor,
      'vehicle_type': vehicleType,
      'current_location': currentLocation != null
          ? {'lat': currentLocation!.latitude, 'lng': currentLocation!.longitude}
          : null,
      'is_online': isOnline,
      'is_available': isAvailable,
      'is_verified': isVerified,
      'license_number': licenseNumber,
      'joining_date': joiningDate?.toIso8601String(),
    };
  }

  /// Create a copy with modified fields
  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? profileImage,
    double? rating,
    int? totalTrips,
    String? vehicleNumber,
    String? vehicleModel,
    String? vehicleColor,
    String? vehicleType,
    LatLng? currentLocation,
    bool? isOnline,
    bool? isAvailable,
    bool? isVerified,
    String? licenseNumber,
    DateTime? joiningDate,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehicleType: vehicleType ?? this.vehicleType,
      currentLocation: currentLocation ?? this.currentLocation,
      isOnline: isOnline ?? this.isOnline,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      joiningDate: joiningDate ?? this.joiningDate,
    );
  }

  /// Get vehicle display info
  String get vehicleInfo => '$vehicleColor $vehicleModel';

  /// Get rating display
  String get ratingDisplay => rating.toStringAsFixed(1);

  /// Create mock driver for demo
  factory DriverModel.mock() {
    return DriverModel(
      id: 'driver_001',
      name: 'Rajesh Kumar',
      phone: '+91 98765 43210',
      rating: 4.8,
      totalTrips: 1250,
      vehicleNumber: 'DL 01 AB 1234',
      vehicleModel: 'Honda City',
      vehicleColor: 'White',
      vehicleType: 'Sedan',
      isOnline: true,
      isAvailable: true,
    );
  }

  @override
  String toString() {
    return 'DriverModel(id: $id, name: $name, vehicle: $vehicleNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DriverModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

