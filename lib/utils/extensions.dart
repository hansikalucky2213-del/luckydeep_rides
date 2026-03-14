import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

/// String Extensions
extension StringExtension on String {
  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Capitalize each word
  String get capitalizeWords {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Check if valid email
  bool get isValidEmail {
    return RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(this);
  }

  /// Check if valid Indian phone number
  bool get isValidPhone {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    return RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned);
  }

  /// Check if valid URL
  bool get isValidUrl {
    return RegExp(r'^https?:\/\/[\w\-]+(\.[\w\-]+)+[/#?]?.*$').hasMatch(this);
  }

  /// Check if numeric
  bool get isNumeric {
    return RegExp(r'^\d+$').hasMatch(this);
  }

  /// Get initials
  String get initials {
    final parts = trim().split(' ');
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  /// Remove all whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  /// Convert to title case
  String get toTitleCase {
    return split(' ')
        .map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }

  /// Truncate with ellipsis
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }

  /// Mask string (for phone, email, etc.)
  String mask({int visibleStart = 2, int visibleEnd = 4, String maskChar = '*'}) {
    if (length <= visibleStart + visibleEnd) return this;
    final start = substring(0, visibleStart);
    final end = substring(length - visibleEnd);
    final masked = maskChar * (length - visibleStart - visibleEnd);
    return '$start$masked$end';
  }
}

/// Nullable String Extensions
extension NullableStringExtension on String? {
  /// Check if null or empty
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Check if not null and not empty
  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  /// Return value or default
  String orDefault([String defaultValue = '']) => this ?? defaultValue;
}

/// DateTime Extensions
extension DateTimeExtension on DateTime {
  /// Format as relative date (Today, Yesterday, etc.)
  String get relativeDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(year, month, day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else if (now.difference(this).inDays < 7) {
      return DateFormat('EEEE').format(this);
    } else {
      return DateFormat('MMM dd, yyyy').format(this);
    }
  }

  /// Format as time only
  String get timeOnly => DateFormat('h:mm a').format(this);

  /// Format as date only
  String get dateOnly => DateFormat('MMM dd, yyyy').format(this);

  /// Format as date and time
  String get dateTime => DateFormat('MMM dd, yyyy • h:mm a').format(this);

  /// Format as short date and time
  String get shortDateTime {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnlyThis = DateTime(year, month, day);

    if (dateOnlyThis == today) {
      return 'Today, ${DateFormat('h:mm a').format(this)}';
    } else if (dateOnlyThis == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, ${DateFormat('h:mm a').format(this)}';
    }
    return DateFormat('MMM dd, h:mm a').format(this);
  }

  /// Format for API
  String get forApi => DateFormat('yyyy-MM-dd').format(this);

  /// Check if today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Check if this week
  bool get isThisWeek {
    final now = DateTime.now();
    return difference(now).inDays.abs() < 7;
  }

  /// Get start of day
  DateTime get startOfDay => DateTime(year, month, day);

  /// Get end of day
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Add business days (excluding weekends)
  DateTime addBusinessDays(int days) {
    DateTime result = this;
    int addedDays = 0;
    while (addedDays < days) {
      result = result.add(const Duration(days: 1));
      if (result.weekday != DateTime.saturday && result.weekday != DateTime.sunday) {
        addedDays++;
      }
    }
    return result;
  }
}

/// Duration Extensions
extension DurationExtension on Duration {
  /// Format as readable string
  String get formatted {
    if (inHours > 0) {
      final hours = inHours;
      final minutes = inMinutes.remainder(60);
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    if (inMinutes > 0) {
      return '${inMinutes}m';
    }
    return '${inSeconds}s';
  }

  /// Format as mm:ss
  String get mmss {
    final minutes = inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

/// Double Extensions
extension DoubleExtension on double {
  /// Format as currency
  String get currency => '₹${toStringAsFixed(0)}';

  /// Format as currency with decimals
  String get currencyWithDecimals => '₹${toStringAsFixed(2)}';

  /// Format as distance
  String get asDistance {
    if (this < 1000) {
      return '${toStringAsFixed(0)} m';
    }
    return '${(this / 1000).toStringAsFixed(1)} km';
  }

  /// Format as km
  String get asKm {
    if (this < 1) {
      return '${(this * 1000).toStringAsFixed(0)} m';
    }
    return '${toStringAsFixed(1)} km';
  }
}

/// Int Extensions
extension IntExtension on int {
  /// Format as duration
  String get asDuration {
    if (this < 60) {
      return '$this min';
    }
    final hours = this ~/ 60;
    final minutes = this % 60;
    return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
  }

  /// Format as currency
  String get currency => '₹$this';

  /// Generate OTP of this length
  String generateOtp() {
    final min = List.filled(this - 1, 0).fold<int>(1, (prev, _) => prev * 10);
    final max = min * 10 - 1;
    return (min + DateTime.now().millisecondsSinceEpoch % (max - min)).toString();
  }
}

/// List Extensions
extension ListExtension<T> on List<T> {
  /// Get first or null
  T? get firstOrNull => isEmpty ? null : first;

  /// Get last or null
  T? get lastOrNull => isEmpty ? null : last;

  /// Get element at index or null
  T? elementAtOrNull(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }

  /// Separate list with separator
  List<T> separatedBy(T separator) {
    if (isEmpty) return [];
    final result = <T>[];
    for (int i = 0; i < length; i++) {
      result.add(this[i]);
      if (i < length - 1) {
        result.add(separator);
      }
    }
    return result;
  }
}

/// LatLng Extensions
extension LatLngExtension on LatLng {
  /// Convert to JSON map
  Map<String, double> toJson() {
    return {'lat': latitude, 'lng': longitude};
  }

  /// Format as string
  String get formatted => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  /// Check if coordinates are valid
  bool get isValid {
    return latitude >= -90 && latitude <= 90 && longitude >= -180 && longitude <= 180;
  }
}

/// BuildContext Extensions
extension ContextExtension on BuildContext {
  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Get status bar height
  double get statusBarHeight => MediaQuery.of(this).padding.top;

  /// Get bottom safe area
  double get bottomSafeArea => MediaQuery.of(this).padding.bottom;

  /// Check if keyboard is visible
  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;

  /// Get theme
  ThemeData get theme => Theme.of(this);

  /// Check if dark mode
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Get text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Get color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Show snackbar
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show success snackbar
  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show error snackbar
  void showErrorSnackBar(String message) {
    showSnackBar(message, isError: true);
  }

  /// Pop with result
  void pop<T>([T? result]) => Navigator.of(this).pop(result);

  /// Push named route
  Future<T?> pushNamed<T>(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushNamed<T>(routeName, arguments: arguments);
  }

  /// Push and remove until
  Future<T?> pushNamedAndRemoveUntil<T>(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushNamedAndRemoveUntil<T>(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }
}

/// Color Extensions
extension ColorExtension on Color {
  /// Darken color
  Color darken([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  /// Lighten color
  Color lighten([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  /// Get contrasting text color
  Color get contrastingTextColor {
    return computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  /// Convert to hex string
  String get toHex {
    return '#${value.toRadixString(16).substring(2).toUpperCase()}';
  }
}

