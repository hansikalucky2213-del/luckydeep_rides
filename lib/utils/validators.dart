/// Validators - Input validation functions
class Validators {
  // Prevent instantiation
  Validators._();

  /// Validate phone number (Indian format)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Remove any spaces or dashes
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');

    if (cleaned.length != 10) {
      return 'Enter valid 10-digit phone number';
    }

    // Indian phone numbers start with 6, 7, 8, or 9
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned)) {
      return 'Enter valid Indian phone number';
    }

    return null;
  }

  /// Validate OTP
  static String? validateOtp(String? value, {int length = 4}) {
    if (value == null || value.isEmpty) {
      return 'OTP is required';
    }

    if (value.length != length) {
      return 'Enter $length-digit OTP';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'OTP must be numeric';
    }

    return null;
  }

  /// Validate name
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }

    if (value.trim().length > 50) {
      return 'Name must be less than 50 characters';
    }

    // Only allow letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Name can only contain letters';
    }

    return null;
  }

  /// Validate email (optional field)
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Email is optional
    }

    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(value)) {
      return 'Enter valid email address';
    }

    return null;
  }

  /// Validate required email
  static String? validateRequiredEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    return validateEmail(value);
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    return null;
  }

  /// Validate promo code
  static String? validatePromoCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter promo code';
    }

    if (value.length < 4) {
      return 'Invalid promo code';
    }

    if (value.length > 20) {
      return 'Promo code too long';
    }

    // Only allow alphanumeric characters
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(value.toUpperCase())) {
      return 'Invalid promo code format';
    }

    return null;
  }

  /// Validate amount
  static String? validateAmount(String? value, {double? min, double? max}) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }

    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Enter valid amount';
    }

    if (amount <= 0) {
      return 'Amount must be greater than 0';
    }

    if (min != null && amount < min) {
      return 'Minimum amount is ₹${min.toStringAsFixed(0)}';
    }

    if (max != null && amount > max) {
      return 'Maximum amount is ₹${max.toStringAsFixed(0)}';
    }

    return null;
  }

  /// Validate UPI ID
  static String? validateUpiId(String? value) {
    if (value == null || value.isEmpty) {
      return 'UPI ID is required';
    }

    // UPI ID format: username@bankhandle
    if (!RegExp(r'^[\w\.\-]+@[\w]+$').hasMatch(value)) {
      return 'Enter valid UPI ID (e.g., user@upi)';
    }

    return null;
  }

  /// Validate card number
  static String? validateCardNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Card number is required';
    }

    // Remove spaces
    final cleaned = value.replaceAll(' ', '');

    if (cleaned.length != 16) {
      return 'Enter valid 16-digit card number';
    }

    if (!RegExp(r'^\d{16}$').hasMatch(cleaned)) {
      return 'Card number must be numeric';
    }

    // Luhn algorithm validation
    if (!_luhnCheck(cleaned)) {
      return 'Invalid card number';
    }

    return null;
  }

  /// Luhn algorithm for card validation
  static bool _luhnCheck(String number) {
    int sum = 0;
    bool alternate = false;

    for (int i = number.length - 1; i >= 0; i--) {
      int n = int.parse(number[i]);

      if (alternate) {
        n *= 2;
        if (n > 9) {
          n = (n % 10) + 1;
        }
      }

      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }

  /// Validate CVV
  static String? validateCvv(String? value) {
    if (value == null || value.isEmpty) {
      return 'CVV is required';
    }

    if (value.length < 3 || value.length > 4) {
      return 'Enter valid CVV';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'CVV must be numeric';
    }

    return null;
  }

  /// Validate expiry date (MM/YY format)
  static String? validateExpiryDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Expiry date is required';
    }

    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
      return 'Enter in MM/YY format';
    }

    final parts = value.split('/');
    final month = int.tryParse(parts[0]) ?? 0;
    final year = int.tryParse(parts[1]) ?? 0;

    if (month < 1 || month > 12) {
      return 'Invalid month';
    }

    final now = DateTime.now();
    final currentYear = now.year % 100;
    final currentMonth = now.month;

    if (year < currentYear || (year == currentYear && month < currentMonth)) {
      return 'Card has expired';
    }

    return null;
  }

  /// Validate vehicle number (Indian format)
  static String? validateVehicleNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vehicle number is required';
    }

    // Indian vehicle number format: XX 00 XX 0000
    final cleaned = value.toUpperCase().replaceAll(' ', '');
    if (!RegExp(r'^[A-Z]{2}\d{2}[A-Z]{1,2}\d{4}$').hasMatch(cleaned)) {
      return 'Enter valid vehicle number';
    }

    return null;
  }

  /// Generic required field validation
  static String? validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate minimum length
  static String? validateMinLength(String? value, int minLength, {String fieldName = 'This field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    if (value.length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }

    return null;
  }

  /// Validate maximum length
  static String? validateMaxLength(String? value, int maxLength, {String fieldName = 'This field'}) {
    if (value != null && value.length > maxLength) {
      return '$fieldName must be less than $maxLength characters';
    }
    return null;
  }
}

