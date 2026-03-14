import 'dart:math';

/// Vehicle Model - Represents a vehicle type for selection
class VehicleModel {
  final String id;
  final String name;
  final String type; // Bike, Auto, Sedan, SUV, Premium
  final String icon;
  final int capacity;
  final double basePrice;
  final double pricePerKm;
  final double pricePerMin;
  final String? badge; // POPULAR, FASTEST, COMFORT, PREMIUM
  final String? discount; // "50% off"
  final int etaMinutes;
  final String description;
  final bool isAvailable;
  final List<String> features;

  VehicleModel({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.capacity,
    required this.basePrice,
    required this.pricePerKm,
    this.pricePerMin = 0.5,
    this.badge,
    this.discount,
    this.etaMinutes = 3,
    this.description = '',
    this.isAvailable = true,
    this.features = const [],
  });

  /// Create VehicleModel from JSON
  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      icon: json['icon'] ?? '🚗',
      capacity: json['capacity'] ?? 4,
      basePrice: (json['base_price'] ?? 0).toDouble(),
      pricePerKm: (json['price_per_km'] ?? 0).toDouble(),
      pricePerMin: (json['price_per_min'] ?? 0.5).toDouble(),
      badge: json['badge'],
      discount: json['discount'],
      etaMinutes: json['eta_minutes'] ?? 3,
      description: json['description'] ?? '',
      isAvailable: json['is_available'] ?? true,
      features: List<String>.from(json['features'] ?? []),
    );
  }

  /// Convert VehicleModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon': icon,
      'capacity': capacity,
      'base_price': basePrice,
      'price_per_km': pricePerKm,
      'price_per_min': pricePerMin,
      'badge': badge,
      'discount': discount,
      'eta_minutes': etaMinutes,
      'description': description,
      'is_available': isAvailable,
      'features': features,
    };
  }

  /// Calculate fare based on distance and duration
  double calculateFare(double distanceKm, {int durationMin = 0}) {
    double fare = basePrice + (distanceKm * pricePerKm) + (durationMin * pricePerMin);
    return fare.roundToDouble();
  }

  /// Calculate fare with discount
  double calculateFareWithDiscount(double distanceKm, {int durationMin = 0, int discountPercent = 0}) {
    double fare = calculateFare(distanceKm, durationMin: durationMin);
    if (discountPercent > 0) {
      fare = fare - (fare * discountPercent / 100);
    }
    return fare.roundToDouble();
  }

  /// Get original fare (before discount) for display
  double? getOriginalFare(double distanceKm, {int durationMin = 0}) {
    if (discount != null) {
      // If there's a discount, calculate higher original price
      double fare = calculateFare(distanceKm, durationMin: durationMin);
      return (fare * 1.5).roundToDouble();
    }
    return null;
  }

  /// Create a copy with modified fields
  VehicleModel copyWith({
    String? id,
    String? name,
    String? type,
    String? icon,
    int? capacity,
    double? basePrice,
    double? pricePerKm,
    double? pricePerMin,
    String? badge,
    String? discount,
    int? etaMinutes,
    String? description,
    bool? isAvailable,
    List<String>? features,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      capacity: capacity ?? this.capacity,
      basePrice: basePrice ?? this.basePrice,
      pricePerKm: pricePerKm ?? this.pricePerKm,
      pricePerMin: pricePerMin ?? this.pricePerMin,
      badge: badge ?? this.badge,
      discount: discount ?? this.discount,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      description: description ?? this.description,
      isAvailable: isAvailable ?? this.isAvailable,
      features: features ?? this.features,
    );
  }

  /// Get all available vehicle types
  static List<VehicleModel> getAllVehicles() {
    return [
      VehicleModel(
        id: 'bike_saver',
        name: 'Bike Saver',
        type: 'Bike',
        icon: '🏍️',
        capacity: 1,
        basePrice: 20,
        pricePerKm: 4,
        badge: 'POPULAR',
        discount: '50% off',
        etaMinutes: 3,
        description: 'Affordable bike rides',
        features: ['Helmet provided', 'Quick pickup'],
      ),
      VehicleModel(
        id: 'bike',
        name: 'Bike',
        type: 'Bike',
        icon: '🏍️',
        capacity: 1,
        basePrice: 50,
        pricePerKm: 8,
        etaMinutes: 3,
        description: 'Standard bike rides',
        features: ['Helmet provided', 'Comfortable ride'],
      ),
      VehicleModel(
        id: 'auto',
        name: 'Auto',
        type: 'Auto',
        icon: '🛺',
        capacity: 3,
        basePrice: 30,
        pricePerKm: 6,
        badge: 'FASTEST',
        etaMinutes: 2,
        description: 'Auto rickshaw rides',
        features: ['No surge', 'Quick pickup'],
      ),
      VehicleModel(
        id: 'mini',
        name: 'LuckyDeep Mini',
        type: 'Hatchback',
        icon: '🚗',
        capacity: 4,
        basePrice: 50,
        pricePerKm: 8,
        etaMinutes: 4,
        description: 'Compact and affordable',
        features: ['AC', 'Music system'],
      ),
      VehicleModel(
        id: 'sedan',
        name: 'LuckyDeep Sedan',
        type: 'Sedan',
        icon: '🚘',
        capacity: 4,
        basePrice: 80,
        pricePerKm: 12,
        badge: 'COMFORT',
        etaMinutes: 5,
        description: 'Comfortable sedans',
        features: ['AC', 'Extra legroom', 'Music system'],
      ),
      VehicleModel(
        id: 'suv',
        name: 'LuckyDeep XL',
        type: 'SUV',
        icon: '🚙',
        capacity: 6,
        basePrice: 120,
        pricePerKm: 15,
        etaMinutes: 6,
        description: 'Spacious SUVs for groups',
        features: ['AC', 'Extra space', 'Luggage capacity'],
      ),
      VehicleModel(
        id: 'premium',
        name: 'LuckyDeep Premium',
        type: 'Premium',
        icon: '🚐',
        capacity: 4,
        basePrice: 150,
        pricePerKm: 20,
        badge: 'PREMIUM',
        etaMinutes: 8,
        description: 'Luxury rides',
        features: ['AC', 'Premium interior', 'Water bottle', 'Newspaper'],
      ),
    ];
  }

  /// Get vehicles by type
  static List<VehicleModel> getVehiclesByType(String type) {
    return getAllVehicles().where((v) => v.type == type).toList();
  }

  /// Get random ETA for demo
  int getRandomEta() {
    return etaMinutes + Random().nextInt(3);
  }

  @override
  String toString() {
    return 'VehicleModel(id: $id, name: $name, type: $type, basePrice: $basePrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

