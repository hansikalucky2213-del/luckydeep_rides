import 'dart:math';

/// Promo/Offer Model - Represents a promo code or offer
class PromoModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final int discountValue;
  final String discountType; // percentage, flat
  final int? maxDiscount;
  final int? minOrderValue;
  final DateTime? validFrom;
  final DateTime validTill;
  final int? usageLimit;
  final int? usedCount;
  final bool isActive;
  final String? termsUrl;
  final List<String> applicableVehicles;
  final String? bankName; // For bank offers
  final String? category; // ride, wallet, referral, bank

  PromoModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountValue,
    this.discountType = 'percentage',
    this.maxDiscount,
    this.minOrderValue,
    this.validFrom,
    required this.validTill,
    this.usageLimit,
    this.usedCount,
    this.isActive = true,
    this.termsUrl,
    this.applicableVehicles = const [],
    this.bankName,
    this.category,
  });

  factory PromoModel.fromJson(Map<String, dynamic> json) {
    return PromoModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      discountValue: json['discount_value'] ?? 0,
      discountType: json['discount_type'] ?? 'percentage',
      maxDiscount: json['max_discount'],
      minOrderValue: json['min_order_value'],
      validFrom: json['valid_from'] != null
          ? DateTime.parse(json['valid_from'])
          : null,
      validTill: json['valid_till'] != null
          ? DateTime.parse(json['valid_till'])
          : DateTime.now().add(const Duration(days: 30)),
      usageLimit: json['usage_limit'],
      usedCount: json['used_count'],
      isActive: json['is_active'] ?? true,
      termsUrl: json['terms_url'],
      applicableVehicles: List<String>.from(json['applicable_vehicles'] ?? []),
      bankName: json['bank_name'],
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'discount_value': discountValue,
      'discount_type': discountType,
      'max_discount': maxDiscount,
      'min_order_value': minOrderValue,
      'valid_from': validFrom?.toIso8601String(),
      'valid_till': validTill.toIso8601String(),
      'usage_limit': usageLimit,
      'used_count': usedCount,
      'is_active': isActive,
      'terms_url': termsUrl,
      'applicable_vehicles': applicableVehicles,
      'bank_name': bankName,
      'category': category,
    };
  }

  /// Calculate discount for a given fare
  int calculateDiscount(int fare) {
    if (minOrderValue != null && fare < minOrderValue!) {
      return 0;
    }

    int discount;
    if (discountType == 'percentage') {
      discount = (fare * discountValue / 100).round();
      if (maxDiscount != null && discount > maxDiscount!) {
        discount = maxDiscount!;
      }
    } else {
      discount = discountValue;
    }

    return min(discount, fare);
  }

  /// Check if promo is valid
  bool get isValid {
    final now = DateTime.now();
    if (!isActive) return false;
    if (validFrom != null && now.isBefore(validFrom!)) return false;
    if (now.isAfter(validTill)) return false;
    if (usageLimit != null && usedCount != null && usedCount! >= usageLimit!) {
      return false;
    }
    return true;
  }

  /// Check if promo is expired
  bool get isExpired => DateTime.now().isAfter(validTill);

  /// Get discount display text
  String get discountText {
    if (discountType == 'percentage') {
      return '$discountValue% off';
    }
    return '₹$discountValue off';
  }

  /// Get validity display text
  String get validityText {
    final diff = validTill.difference(DateTime.now());
    if (diff.isNegative) return 'Expired';
    if (diff.inDays > 0) return 'Valid for ${diff.inDays} days';
    if (diff.inHours > 0) return 'Valid for ${diff.inHours} hours';
    return 'Expiring soon';
  }

  /// Get sample promos for demo
  static List<PromoModel> getSamplePromos() {
    final now = DateTime.now();
    return [
      PromoModel(
        id: 'promo_001',
        code: 'FIRST50',
        title: 'First Ride Offer',
        description: 'Get 50% off on your first ride',
        discountValue: 50,
        discountType: 'percentage',
        maxDiscount: 100,
        validTill: now.add(const Duration(days: 30)),
        category: 'ride',
      ),
      PromoModel(
        id: 'promo_002',
        code: 'SAVE100',
        title: 'Flat ₹100 Off',
        description: 'Save ₹100 on rides above ₹500',
        discountValue: 100,
        discountType: 'flat',
        minOrderValue: 500,
        validTill: now.add(const Duration(days: 15)),
        category: 'ride',
      ),
      PromoModel(
        id: 'promo_003',
        code: 'WEEKEND25',
        title: 'Weekend Special',
        description: 'Get 25% off on weekend rides',
        discountValue: 25,
        discountType: 'percentage',
        maxDiscount: 150,
        minOrderValue: 200,
        validTill: now.add(const Duration(days: 7)),
        category: 'ride',
      ),
      PromoModel(
        id: 'promo_004',
        code: 'HDFC10',
        title: 'HDFC Bank Offer',
        description: '10% cashback with HDFC cards',
        discountValue: 10,
        discountType: 'percentage',
        maxDiscount: 200,
        minOrderValue: 300,
        validTill: now.add(const Duration(days: 60)),
        bankName: 'HDFC Bank',
        category: 'bank',
      ),
      PromoModel(
        id: 'promo_005',
        code: 'REFER50',
        title: 'Referral Bonus',
        description: 'Get ₹50 for every friend you refer',
        discountValue: 50,
        discountType: 'flat',
        validTill: now.add(const Duration(days: 90)),
        category: 'referral',
      ),
    ];
  }

  /// Get bank offers
  static List<PromoModel> getBankOffers() {
    return getSamplePromos().where((p) => p.category == 'bank').toList();
  }

  /// Get ride offers
  static List<PromoModel> getRideOffers() {
    return getSamplePromos().where((p) => p.category == 'ride').toList();
  }

  @override
  String toString() => 'PromoModel(code: $code, discount: $discountText)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PromoModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

