/// User Model - Represents a passenger/user in the app
class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? profileImage;
  final double rating;
  final int totalRides;
  final DateTime createdAt;
  final bool isVerified;
  final String? referralCode;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.profileImage,
    this.rating = 5.0,
    this.totalRides = 0,
    required this.createdAt,
    this.isVerified = false,
    this.referralCode,
  });

  /// Create UserModel from JSON (API response)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      profileImage: json['profile_image'],
      rating: (json['rating'] ?? 5.0).toDouble(),
      totalRides: json['total_rides'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      isVerified: json['is_verified'] ?? false,
      referralCode: json['referral_code'],
    );
  }

  /// Convert UserModel to JSON (for API requests)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'profile_image': profileImage,
      'rating': rating,
      'total_rides': totalRides,
      'created_at': createdAt.toIso8601String(),
      'is_verified': isVerified,
      'referral_code': referralCode,
    };
  }

  /// Create a copy with modified fields
  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? profileImage,
    double? rating,
    int? totalRides,
    DateTime? createdAt,
    bool? isVerified,
    String? referralCode,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
      referralCode: referralCode ?? this.referralCode,
    );
  }

  /// Create empty user for initial state
  factory UserModel.empty() {
    return UserModel(
      id: '',
      name: '',
      phone: '',
      createdAt: DateTime.now(),
    );
  }

  /// Check if user is empty
  bool get isEmpty => id.isEmpty;
  bool get isNotEmpty => id.isNotEmpty;

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, phone: $phone, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

