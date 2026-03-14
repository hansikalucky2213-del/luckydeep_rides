import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/models.dart';
import 'location_service.dart';

/// Ride Service - Handles all ride/booking related operations
/// This is a mock service for demo. In production, replace with actual API calls.
class RideService {
  // Simulate API delay
  static const Duration _mockDelay = Duration(milliseconds: 500);

  // ===== VEHICLE OPERATIONS =====

  /// Get available vehicles with fare calculation
  static Future<List<VehicleWithFare>> getAvailableVehicles({
    required LatLng pickup,
    required LatLng drop,
  }) async {
    await Future.delayed(_mockDelay);

    // Calculate distance
    final distanceMeters = LocationService.calculateDistance(pickup, drop);
    final distanceKm = distanceMeters / 1000;

    // Get all vehicles
    final vehicles = VehicleModel.getAllVehicles();

    // Calculate fare for each vehicle
    return vehicles.map((vehicle) {
      final fare = vehicle.calculateFare(distanceKm);
      final originalFare = vehicle.getOriginalFare(distanceKm);
      final eta = vehicle.etaMinutes + Random().nextInt(3);

      return VehicleWithFare(
        vehicle: vehicle,
        fare: fare,
        originalFare: originalFare,
        eta: eta,
        distanceKm: distanceKm,
      );
    }).toList();
  }

  /// Get fare estimate for a vehicle type
  static Future<FareEstimate?> getFareEstimate({
    required LatLng pickup,
    required LatLng drop,
    required String vehicleType,
  }) async {
    await Future.delayed(_mockDelay);

    // Get directions
    final directions = await LocationService.getDirections(pickup, drop);
    if (directions == null) return null;

    // Find vehicle
    final vehicles = VehicleModel.getAllVehicles();
    final vehicle = vehicles.firstWhere(
      (v) => v.type == vehicleType || v.id == vehicleType,
      orElse: () => vehicles.first,
    );

    final distanceKm = directions.distanceKm;
    final durationMin = directions.durationMinutes;

    final distanceCharge = distanceKm * vehicle.pricePerKm;
    final timeCharge = durationMin * vehicle.pricePerMin;
    final totalFare = vehicle.basePrice + distanceCharge + timeCharge;

    return FareEstimate(
      distance: distanceKm,
      duration: durationMin,
      baseFare: vehicle.basePrice,
      distanceCharge: distanceCharge,
      timeCharge: timeCharge,
      totalFare: totalFare.roundToDouble(),
    );
  }

  // ===== RIDE OPERATIONS =====

  /// Create a new ride request
  static Future<TripModel> createRide({
    required LocationModel pickup,
    required LocationModel drop,
    required VehicleModel vehicle,
    required double fare,
    String paymentMethod = 'cash',
    String? promoCode,
    bool isForOther = false,
    String? passengerName,
    String? passengerPhone,
  }) async {
    await Future.delayed(_mockDelay);

    // Generate trip ID and OTP
    final tripId = _generateTripId();
    final otp = _generateOtp();

    // Calculate distance
    final distanceMeters = LocationService.calculateDistance(
      pickup.toLatLng(),
      drop.toLatLng(),
    );

    // Create trip
    final trip = TripModel(
      id: tripId,
      passengerId: 'user_001', // Current user ID
      pickupLocation: pickup,
      dropLocation: drop,
      vehicle: vehicle,
      vehicleType: vehicle.type,
      distance: distanceMeters / 1000,
      duration: (distanceMeters / 500).round(), // Estimate ~30 km/h avg
      baseFare: fare,
      finalAmount: fare,
      status: TripStatus.searching,
      otp: otp,
      createdAt: DateTime.now(),
      paymentMethod: paymentMethod,
      isForOther: isForOther,
      passengerName: passengerName,
      passengerPhone: passengerPhone,
      promoCode: promoCode,
    );

    return trip;
  }

  /// Simulate driver search and assignment
  static Future<TripModel> searchAndAssignDriver(TripModel trip) async {
    // Simulate search time (2-5 seconds)
    await Future.delayed(Duration(seconds: 2 + Random().nextInt(3)));

    // Create mock driver
    final driver = DriverModel.mock();

    // Update trip with driver
    return trip.copyWith(
      status: TripStatus.assigned,
      driverId: driver.id,
      driver: driver,
      acceptedAt: DateTime.now(),
    );
  }

  /// Start ride
  static Future<TripModel> startRide(TripModel trip) async {
    await Future.delayed(_mockDelay);

    return trip.copyWith(
      status: TripStatus.inProgress,
      startedAt: DateTime.now(),
    );
  }

  /// Complete ride
  static Future<TripModel> completeRide(TripModel trip) async {
    await Future.delayed(_mockDelay);

    return trip.copyWith(
      status: TripStatus.completed,
      completedAt: DateTime.now(),
      paymentStatus: 'completed',
    );
  }

  /// Cancel ride
  static Future<TripModel> cancelRide(
    TripModel trip, {
    required String reason,
    required String cancelledBy,
  }) async {
    await Future.delayed(_mockDelay);

    return trip.copyWith(
      status: TripStatus.cancelled,
      cancelledAt: DateTime.now(),
      cancellationReason: reason,
      cancelledBy: cancelledBy,
    );
  }

  /// Rate driver
  static Future<TripModel> rateDriver(
    TripModel trip, {
    required double rating,
    String? feedback,
  }) async {
    await Future.delayed(_mockDelay);

    return trip.copyWith(
      driverRating: rating,
      driverFeedback: feedback,
    );
  }

  // ===== TRIP HISTORY =====

  /// Get trip history
  static Future<List<TripModel>> getTripHistory({
    int page = 1,
    int limit = 10,
    TripStatus? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    await Future.delayed(_mockDelay);

    // Return sample trips
    return _getSampleTrips()
        .where((trip) {
          if (status != null && trip.status != status) return false;
          if (fromDate != null && trip.createdAt.isBefore(fromDate)) return false;
          if (toDate != null && trip.createdAt.isAfter(toDate)) return false;
          return true;
        })
        .skip((page - 1) * limit)
        .take(limit)
        .toList();
  }

  /// Get active ride (if any)
  static Future<TripModel?> getActiveRide() async {
    await Future.delayed(_mockDelay);
    // For demo, return null (no active ride)
    return null;
  }

  /// Get trip by ID
  static Future<TripModel?> getTripById(String tripId) async {
    await Future.delayed(_mockDelay);

    final trips = _getSampleTrips();
    try {
      return trips.firstWhere((t) => t.id == tripId);
    } catch (e) {
      return null;
    }
  }

  // ===== PROMO OPERATIONS =====

  /// Validate promo code
  static Future<PromoValidationResult> validatePromoCode({
    required String code,
    required double fare,
    String? vehicleType,
  }) async {
    await Future.delayed(_mockDelay);

    // Find promo
    final promos = PromoModel.getSamplePromos();
    final promo = promos.cast<PromoModel?>().firstWhere(
      (p) => p!.code.toUpperCase() == code.toUpperCase(),
      orElse: () => null,
    );

    if (promo == null) {
      return PromoValidationResult(
        isValid: false,
        message: 'Invalid promo code',
      );
    }

    if (!promo.isValid) {
      return PromoValidationResult(
        isValid: false,
        message: promo.isExpired ? 'Promo code has expired' : 'Promo code is not active',
      );
    }

    if (promo.minOrderValue != null && fare < promo.minOrderValue!) {
      return PromoValidationResult(
        isValid: false,
        message: 'Minimum order value is ₹${promo.minOrderValue}',
      );
    }

    final discount = promo.calculateDiscount(fare.round());

    return PromoValidationResult(
      isValid: true,
      promo: promo,
      discount: discount.toDouble(),
      message: 'Promo applied! You save ₹$discount',
    );
  }

  /// Get available promos
  static Future<List<PromoModel>> getAvailablePromos() async {
    await Future.delayed(_mockDelay);
    return PromoModel.getSamplePromos().where((p) => p.isValid).toList();
  }

  // ===== PRIVATE HELPERS =====

  static String _generateTripId() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toString().substring(6);
    final random = (1000 + Random().nextInt(9000)).toString();
    return 'TRIP$timestamp$random';
  }

  static String _generateOtp() {
    return (1000 + Random().nextInt(9000)).toString();
  }

  static List<TripModel> _getSampleTrips() {
    final now = DateTime.now();

    return [
      TripModel(
        id: 'TRIP001',
        passengerId: 'user_001',
        pickupLocation: LocationModel(
          latitude: 28.6139,
          longitude: 77.2090,
          address: '12, Palm Avenue, Greenwood Estate',
        ),
        dropLocation: LocationModel(
          latitude: 28.6280,
          longitude: 77.2195,
          address: 'Tech Plaza, Sector 45, Cyber City',
        ),
        vehicleType: 'Sedan',
        distance: 4.2,
        duration: 15,
        baseFare: 120,
        finalAmount: 120,
        status: TripStatus.completed,
        createdAt: now.subtract(const Duration(hours: 2)),
        completedAt: now.subtract(const Duration(hours: 1, minutes: 45)),
        driver: DriverModel.mock(),
        driverRating: 5,
      ),
      TripModel(
        id: 'TRIP002',
        passengerId: 'user_001',
        pickupLocation: LocationModel(
          latitude: 28.6139,
          longitude: 77.2090,
          address: 'Home - Greenwood Estate',
        ),
        dropLocation: LocationModel(
          latitude: 28.5355,
          longitude: 77.3910,
          address: 'Office - Cyber Park',
        ),
        vehicleType: 'Auto',
        distance: 8.5,
        duration: 25,
        baseFare: 180,
        finalAmount: 180,
        status: TripStatus.completed,
        createdAt: now.subtract(const Duration(days: 1)),
        completedAt: now.subtract(const Duration(days: 1)).add(const Duration(minutes: 25)),
        driver: DriverModel.mock().copyWith(name: 'Amit Singh', vehicleNumber: 'DL 02 CD 5678'),
        driverRating: 4,
      ),
      TripModel(
        id: 'TRIP003',
        passengerId: 'user_001',
        pickupLocation: LocationModel(
          latitude: 28.6139,
          longitude: 77.2090,
          address: 'Mall Road Shopping Center',
        ),
        dropLocation: LocationModel(
          latitude: 28.6280,
          longitude: 77.2195,
          address: '12, Palm Avenue, Greenwood',
        ),
        vehicleType: 'Bike',
        distance: 3.8,
        duration: 12,
        baseFare: 95,
        finalAmount: 95,
        status: TripStatus.completed,
        createdAt: now.subtract(const Duration(days: 3)),
        driver: DriverModel.mock().copyWith(name: 'Vikram', vehicleNumber: 'DL 03 EF 9012'),
      ),
      TripModel(
        id: 'TRIP004',
        passengerId: 'user_001',
        pickupLocation: LocationModel(
          latitude: 28.6139,
          longitude: 77.2090,
          address: 'Home - Greenwood Estate',
        ),
        dropLocation: LocationModel(
          latitude: 28.6280,
          longitude: 77.2195,
          address: 'City Center Mall',
        ),
        vehicleType: 'Sedan',
        distance: 5.0,
        duration: 18,
        baseFare: 150,
        finalAmount: 150,
        status: TripStatus.cancelled,
        createdAt: now.subtract(const Duration(days: 5)),
        cancelledAt: now.subtract(const Duration(days: 5)),
        cancellationReason: 'Change in plans',
        cancelledBy: 'passenger',
      ),
    ];
  }
}

/// Vehicle with calculated fare
class VehicleWithFare {
  final VehicleModel vehicle;
  final double fare;
  final double? originalFare;
  final int eta;
  final double distanceKm;

  VehicleWithFare({
    required this.vehicle,
    required this.fare,
    this.originalFare,
    required this.eta,
    required this.distanceKm,
  });

  String get formattedFare => '₹${fare.toStringAsFixed(0)}';
  String get formattedOriginalFare => originalFare != null ? '₹${originalFare!.toStringAsFixed(0)}' : '';
  String get formattedEta => '$eta min';
}

/// Promo validation result
class PromoValidationResult {
  final bool isValid;
  final PromoModel? promo;
  final double? discount;
  final String message;

  PromoValidationResult({
    required this.isValid,
    this.promo,
    this.discount,
    required this.message,
  });
}

