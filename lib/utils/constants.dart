import 'package:flutter/material.dart';

/// App Constants - All static values used across the app
class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // ===== APP INFO =====
  static const String appName = 'LuckyDeep Rides';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String appTagline = 'Your ride, your way';

  // ===== API CONFIGURATION =====
  static const String baseUrl = 'https://api.luckydeeprides.com';
  static const String apiVersion = 'v1';
  static const int apiTimeout = 30; // seconds
  static const int connectionTimeout = 15; // seconds

  // ===== GOOGLE MAPS =====
  static const String googleMapsApiKey = 'AIzaSyATuKJy1XaJXIXYZShE8lgt_iVuxH3Dh6Q';
  static const double defaultMapZoom = 15.0;
  static const double routeMapZoom = 13.0;
  static const double cityZoom = 12.0;

  // ===== RIDE CONFIGURATION =====
  static const int otpLength = 4;
  static const int maxPassengers = 6;
  static const int searchRadiusMeters = 5000; // 5 km
  static const int driverSearchTimeout = 120; // seconds
  static const int maxSavedPlaces = 50;
  static const int maxSavedRoutes = 20;

  // ===== PRICING =====
  static const double minFare = 20.0;
  static const double cancellationFee = 25.0;
  static const double waitingChargePerMin = 2.0;
  static const List<int> boostAmounts = [10, 20, 30, 50];

  // ===== ANIMATION DURATIONS =====
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 2);

  // ===== DEBOUNCE =====
  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const Duration inputDebounce = Duration(milliseconds: 300);

  // ===== STORAGE KEYS =====
  static const String keyUser = 'user';
  static const String keyToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyPhoneNumber = 'phoneNumber';
  static const String keyUserName = 'userName';
  static const String keySavedPlaces = 'saved_places';
  static const String keySavedRoutes = 'saved_routes';
  static const String keySavedPassengers = 'saved_passengers';
  static const String keyPaymentMethods = 'payment_methods';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyNotificationsEnabled = 'notifications_enabled';

  // ===== VALIDATION =====
  static const int phoneLength = 10;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;

  // ===== SUPPORT =====
  static const String supportEmail = 'support@luckydeeprides.com';
  static const String supportPhone = '+91 1800 123 4567';
  static const String emergencyNumber = '112';
  static const String policeNumber = '100';
  static const String ambulanceNumber = '108';

  // ===== SOCIAL LINKS =====
  static const String websiteUrl = 'https://luckydeeprides.com';
  static const String privacyPolicyUrl = 'https://luckydeeprides.com/privacy';
  static const String termsUrl = 'https://luckydeeprides.com/terms';
  static const String faqUrl = 'https://luckydeeprides.com/faq';

  // ===== VEHICLE TYPES =====
  static const List<String> vehicleTypes = [
    'Bike',
    'Auto',
    'Hatchback',
    'Sedan',
    'SUV',
    'Premium',
  ];

  // ===== CANCELLATION REASONS =====
  static const List<String> cancellationReasons = [
    'Driver is too far',
    'Waiting for too long',
    'Found another ride',
    'Change in plans',
    'Booked by mistake',
    'Driver not responding',
    'Other',
  ];

  // ===== RATING TAGS =====
  static const List<String> positiveRatingTags = [
    'Clean Vehicle',
    'Safe Driving',
    'Polite',
    'On Time',
    'Helpful',
    'Professional',
  ];

  static const List<String> negativeRatingTags = [
    'Late Arrival',
    'Rash Driving',
    'Unprofessional',
    'Dirty Vehicle',
    'Rude Behavior',
    'Wrong Route',
  ];

  // ===== TIP AMOUNTS =====
  static const List<int> tipAmounts = [10, 20, 30, 50];
}

/// App Colors - Custom color palette
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFFFFC700);
  static const Color primaryDark = Color(0xFFE5B300);
  static const Color primaryLight = Color(0xFFFFD84D);

  // Secondary Colors
  static const Color secondary = Color(0xFF0A2540);
  static const Color secondaryLight = Color(0xFF1E3A5F);

  // Accent Colors
  static const Color accent = Color(0xFF2196F3);
  static const Color accentLight = Color(0xFFE3F2FD);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFFE3F2FD);

  // Neutral Colors
  static const Color background = Color(0xFFF8F9FA);
  static const Color backgroundDark = Color(0xFF0A101C);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF334155);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Map Colors
  static const Color mapPickup = Color(0xFF4CAF50);
  static const Color mapDrop = Color(0xFFE53935);
  static const Color mapRoute = Color(0xFF2196F3);
  static const Color mapDriver = Color(0xFF1E88E5);

  // Vehicle Badge Colors
  static const Color badgePopular = Color(0xFFFF9800);
  static const Color badgeFastest = Color(0xFF4CAF50);
  static const Color badgeComfort = Color(0xFF2196F3);
  static const Color badgePremium = Color(0xFF9C27B0);
}

/// App Text Styles
class AppTextStyles {
  AppTextStyles._();

  // Headings
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.3,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle h4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  // Body
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
  );

  // Labels
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  // Button
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  // Caption
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );
}

/// App Spacing
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// App Radius
class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double full = 999;
}

