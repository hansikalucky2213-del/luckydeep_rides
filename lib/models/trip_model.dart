import 'location_model.dart';
import 'driver_model.dart';
import 'vehicle_model.dart';

/// Trip Status Enum
enum TripStatus {
  pending,      // Initial state
  searching,    // Searching for driver
  assigned,     // Driver assigned
  arriving,     // Driver arriving to pickup
  arrived,      // Driver arrived at pickup
  inProgress,   // Trip started
  completed,    // Trip completed
  cancelled,    // Trip cancelled
}

/// Trip Model - Represents a ride/trip
class TripModel {
  final String id;
  final String passengerId;
  final String? driverId;
  final LocationModel pickupLocation;
  final LocationModel dropLocation;
  final VehicleModel? vehicle;
  final String vehicleType;
  final double distance; // in km
  final int duration; // in minutes
  final double baseFare;
  final double? discount;
  final double? tip;
  final double finalAmount;
  final TripStatus status;
  final String? otp;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final String? cancelledBy; // passenger, driver, system
  final String paymentMethod;
  final String? paymentStatus;
  final String? paymentId;
  final DriverModel? driver;
  final double? driverRating;
  final String? driverFeedback;
  final String? passengerName;
  final String? passengerPhone;
  final bool isForOther;
  final String? promoCode;

  TripModel({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.pickupLocation,
    required this.dropLocation,
    this.vehicle,
    required this.vehicleType,
    required this.distance,
    required this.duration,
    required this.baseFare,
    this.discount,
    this.tip,
    required this.finalAmount,
    required this.status,
    this.otp,
    required this.createdAt,
    this.scheduledAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancellationReason,
    this.cancelledBy,
    this.paymentMethod = 'cash',
    this.paymentStatus,
    this.paymentId,
    this.driver,
    this.driverRating,
    this.driverFeedback,
    this.passengerName,
    this.passengerPhone,
    this.isForOther = false,
    this.promoCode,
  });

  /// Create TripModel from JSON
  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id'] ?? '',
      passengerId: json['passenger_id'] ?? '',
      driverId: json['driver_id'],
      pickupLocation: LocationModel.fromJson(json['pickup_location'] ?? {}),
      dropLocation: LocationModel.fromJson(json['drop_location'] ?? {}),
      vehicle: json['vehicle'] != null
          ? VehicleModel.fromJson(json['vehicle'])
          : null,
      vehicleType: json['vehicle_type'] ?? '',
      distance: (json['distance'] ?? 0).toDouble(),
      duration: json['duration'] ?? 0,
      baseFare: (json['base_fare'] ?? 0).toDouble(),
      discount: json['discount']?.toDouble(),
      tip: json['tip']?.toDouble(),
      finalAmount: (json['final_amount'] ?? 0).toDouble(),
      status: _parseStatus(json['status']),
      otp: json['otp'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.parse(json['scheduled_at'])
          : null,
      acceptedAt: json['accepted_at'] != null
          ? DateTime.parse(json['accepted_at'])
          : null,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'])
          : null,
      cancellationReason: json['cancellation_reason'],
      cancelledBy: json['cancelled_by'],
      paymentMethod: json['payment_method'] ?? 'cash',
      paymentStatus: json['payment_status'],
      paymentId: json['payment_id'],
      driver: json['driver'] != null
          ? DriverModel.fromJson(json['driver'])
          : null,
      driverRating: json['driver_rating']?.toDouble(),
      driverFeedback: json['driver_feedback'],
      passengerName: json['passenger_name'],
      passengerPhone: json['passenger_phone'],
      isForOther: json['is_for_other'] ?? false,
      promoCode: json['promo_code'],
    );
  }

  /// Convert TripModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'passenger_id': passengerId,
      'driver_id': driverId,
      'pickup_location': pickupLocation.toJson(),
      'drop_location': dropLocation.toJson(),
      'vehicle': vehicle?.toJson(),
      'vehicle_type': vehicleType,
      'distance': distance,
      'duration': duration,
      'base_fare': baseFare,
      'discount': discount,
      'tip': tip,
      'final_amount': finalAmount,
      'status': status.name,
      'otp': otp,
      'created_at': createdAt.toIso8601String(),
      'scheduled_at': scheduledAt?.toIso8601String(),
      'accepted_at': acceptedAt?.toIso8601String(),
      'started_at': startedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'cancellation_reason': cancellationReason,
      'cancelled_by': cancelledBy,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'payment_id': paymentId,
      'driver': driver?.toJson(),
      'driver_rating': driverRating,
      'driver_feedback': driverFeedback,
      'passenger_name': passengerName,
      'passenger_phone': passengerPhone,
      'is_for_other': isForOther,
      'promo_code': promoCode,
    };
  }

  /// Parse status from string
  static TripStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return TripStatus.pending;
      case 'searching':
        return TripStatus.searching;
      case 'assigned':
        return TripStatus.assigned;
      case 'arriving':
        return TripStatus.arriving;
      case 'arrived':
        return TripStatus.arrived;
      case 'in_progress':
      case 'inprogress':
        return TripStatus.inProgress;
      case 'completed':
        return TripStatus.completed;
      case 'cancelled':
        return TripStatus.cancelled;
      default:
        return TripStatus.pending;
    }
  }

  /// Create a copy with modified fields
  TripModel copyWith({
    String? id,
    String? passengerId,
    String? driverId,
    LocationModel? pickupLocation,
    LocationModel? dropLocation,
    VehicleModel? vehicle,
    String? vehicleType,
    double? distance,
    int? duration,
    double? baseFare,
    double? discount,
    double? tip,
    double? finalAmount,
    TripStatus? status,
    String? otp,
    DateTime? createdAt,
    DateTime? scheduledAt,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
    String? cancelledBy,
    String? paymentMethod,
    String? paymentStatus,
    String? paymentId,
    DriverModel? driver,
    double? driverRating,
    String? driverFeedback,
    String? passengerName,
    String? passengerPhone,
    bool? isForOther,
    String? promoCode,
  }) {
    return TripModel(
      id: id ?? this.id,
      passengerId: passengerId ?? this.passengerId,
      driverId: driverId ?? this.driverId,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropLocation: dropLocation ?? this.dropLocation,
      vehicle: vehicle ?? this.vehicle,
      vehicleType: vehicleType ?? this.vehicleType,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      baseFare: baseFare ?? this.baseFare,
      discount: discount ?? this.discount,
      tip: tip ?? this.tip,
      finalAmount: finalAmount ?? this.finalAmount,
      status: status ?? this.status,
      otp: otp ?? this.otp,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentId: paymentId ?? this.paymentId,
      driver: driver ?? this.driver,
      driverRating: driverRating ?? this.driverRating,
      driverFeedback: driverFeedback ?? this.driverFeedback,
      passengerName: passengerName ?? this.passengerName,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      isForOther: isForOther ?? this.isForOther,
      promoCode: promoCode ?? this.promoCode,
    );
  }

  /// Get status display text
  String get statusText {
    switch (status) {
      case TripStatus.pending:
        return 'Pending';
      case TripStatus.searching:
        return 'Searching for driver';
      case TripStatus.assigned:
        return 'Driver assigned';
      case TripStatus.arriving:
        return 'Driver arriving';
      case TripStatus.arrived:
        return 'Driver arrived';
      case TripStatus.inProgress:
        return 'Trip in progress';
      case TripStatus.completed:
        return 'Completed';
      case TripStatus.cancelled:
        return 'Cancelled';
    }
  }

  /// Check if trip is active
  bool get isActive {
    return status != TripStatus.completed && status != TripStatus.cancelled;
  }

  /// Check if trip is completed
  bool get isCompleted => status == TripStatus.completed;

  /// Check if trip is cancelled
  bool get isCancelled => status == TripStatus.cancelled;

  /// Get formatted distance
  String get formattedDistance {
    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)} m';
    }
    return '${distance.toStringAsFixed(1)} km';
  }

  /// Get formatted duration
  String get formattedDuration {
    if (duration < 60) {
      return '$duration min';
    }
    final hours = duration ~/ 60;
    final mins = duration % 60;
    return '${hours}h ${mins}m';
  }

  /// Get formatted fare
  String get formattedFare => '₹${finalAmount.toStringAsFixed(0)}';

  @override
  String toString() {
    return 'TripModel(id: $id, status: $status, fare: $finalAmount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Create Trip Request - For booking a new trip
class CreateTripRequest {
  final LocationModel pickupLocation;
  final LocationModel dropLocation;
  final String vehicleType;
  final String paymentMethod;
  final String? promoCode;
  final bool isForOther;
  final String? passengerName;
  final String? passengerPhone;
  final DateTime? scheduledAt;

  CreateTripRequest({
    required this.pickupLocation,
    required this.dropLocation,
    required this.vehicleType,
    this.paymentMethod = 'cash',
    this.promoCode,
    this.isForOther = false,
    this.passengerName,
    this.passengerPhone,
    this.scheduledAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'pickup_location': pickupLocation.toJson(),
      'drop_location': dropLocation.toJson(),
      'vehicle_type': vehicleType,
      'payment_method': paymentMethod,
      'promo_code': promoCode,
      'is_for_other': isForOther,
      'passenger_name': passengerName,
      'passenger_phone': passengerPhone,
      'scheduled_at': scheduledAt?.toIso8601String(),
    };
  }
}

/// Fare Estimate Response
class FareEstimate {
  final double distance;
  final int duration;
  final double baseFare;
  final double distanceCharge;
  final double timeCharge;
  final double? surgeFactor;
  final double? discount;
  final double totalFare;

  FareEstimate({
    required this.distance,
    required this.duration,
    required this.baseFare,
    required this.distanceCharge,
    this.timeCharge = 0,
    this.surgeFactor,
    this.discount,
    required this.totalFare,
  });

  factory FareEstimate.fromJson(Map<String, dynamic> json) {
    return FareEstimate(
      distance: (json['distance'] ?? 0).toDouble(),
      duration: json['duration'] ?? 0,
      baseFare: (json['base_fare'] ?? 0).toDouble(),
      distanceCharge: (json['distance_charge'] ?? 0).toDouble(),
      timeCharge: (json['time_charge'] ?? 0).toDouble(),
      surgeFactor: json['surge_factor']?.toDouble(),
      discount: json['discount']?.toDouble(),
      totalFare: (json['total_fare'] ?? 0).toDouble(),
    );
  }

  String get formattedFare => '₹${totalFare.toStringAsFixed(0)}';
}

