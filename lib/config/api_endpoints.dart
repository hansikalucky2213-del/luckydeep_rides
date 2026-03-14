/// API Endpoints - All API endpoints for backend integration
/// Replace these with actual API URLs when connecting to backend
class ApiEndpoints {
  // Prevent instantiation
  ApiEndpoints._();

  // ===== BASE URL =====
  static const String baseUrl = 'https://api.luckydeeprides.com';
  static const String apiVersion = 'v1';
  static String get apiUrl => '$baseUrl/api/$apiVersion';

  // ===== AUTH ENDPOINTS =====
  static String get sendOtp => '$apiUrl/auth/send-otp';
  static String get verifyOtp => '$apiUrl/auth/verify-otp';
  static String get resendOtp => '$apiUrl/auth/resend-otp';
  static String get logout => '$apiUrl/auth/logout';
  static String get refreshToken => '$apiUrl/auth/refresh-token';

  // ===== USER ENDPOINTS =====
  static String get getProfile => '$apiUrl/user/profile';
  static String get updateProfile => '$apiUrl/user/profile';
  static String get uploadProfileImage => '$apiUrl/user/profile/image';
  static String get deleteAccount => '$apiUrl/user/account';
  static String get getUserSettings => '$apiUrl/user/settings';
  static String get updateUserSettings => '$apiUrl/user/settings';

  // ===== RIDE ENDPOINTS =====
  static String get createRide => '$apiUrl/rides';
  static String getRide(String id) => '$apiUrl/rides/$id';
  static String get getActiveRide => '$apiUrl/rides/active';
  static String cancelRide(String id) => '$apiUrl/rides/$id/cancel';
  static String startRide(String id) => '$apiUrl/rides/$id/start';
  static String completeRide(String id) => '$apiUrl/rides/$id/complete';
  static String rateRide(String id) => '$apiUrl/rides/$id/rate';
  static String get rideHistory => '$apiUrl/rides/history';
  static String get fareEstimate => '$apiUrl/rides/fare-estimate';

  // ===== DRIVER ENDPOINTS =====
  static String getDriver(String id) => '$apiUrl/drivers/$id';
  static String get nearbyDrivers => '$apiUrl/drivers/nearby';
  static String driverLocation(String id) => '$apiUrl/drivers/$id/location';

  // ===== VEHICLE ENDPOINTS =====
  static String get getVehicles => '$apiUrl/vehicles';
  static String getVehicle(String id) => '$apiUrl/vehicles/$id';
  static String get getVehicleTypes => '$apiUrl/vehicles/types';

  // ===== LOCATION ENDPOINTS =====
  static String get searchPlaces => '$apiUrl/places/search';
  static String get placeDetails => '$apiUrl/places/details';
  static String get reverseGeocode => '$apiUrl/places/reverse-geocode';
  static String get getDirections => '$apiUrl/places/directions';

  // ===== SAVED PLACES ENDPOINTS =====
  static String get savedPlaces => '$apiUrl/places/saved';
  static String savedPlace(String id) => '$apiUrl/places/saved/$id';
  static String get savedRoutes => '$apiUrl/routes/saved';
  static String savedRoute(String id) => '$apiUrl/routes/saved/$id';

  // ===== PAYMENT ENDPOINTS =====
  static String get getPaymentMethods => '$apiUrl/payments/methods';
  static String get addPaymentMethod => '$apiUrl/payments/methods';
  static String deletePaymentMethod(String id) => '$apiUrl/payments/methods/$id';
  static String get setDefaultPaymentMethod => '$apiUrl/payments/methods/default';
  static String get getWallet => '$apiUrl/payments/wallet';
  static String get addMoneyToWallet => '$apiUrl/payments/wallet/add';
  static String get withdrawFromWallet => '$apiUrl/payments/wallet/withdraw';
  static String get getTransactions => '$apiUrl/payments/transactions';
  static String get processPayment => '$apiUrl/payments/process';

  // ===== PROMO ENDPOINTS =====
  static String get getPromos => '$apiUrl/promos';
  static String validatePromo(String code) => '$apiUrl/promos/$code/validate';
  static String get applyPromo => '$apiUrl/promos/apply';

  // ===== EMERGENCY ENDPOINTS =====
  static String get getEmergencyContacts => '$apiUrl/emergency/contacts';
  static String get addEmergencyContact => '$apiUrl/emergency/contacts';
  static String deleteEmergencyContact(String id) => '$apiUrl/emergency/contacts/$id';
  static String get triggerSos => '$apiUrl/emergency/sos';
  static String get shareTripLocation => '$apiUrl/emergency/share-location';

  // ===== NOTIFICATION ENDPOINTS =====
  static String get registerFcmToken => '$apiUrl/notifications/register';
  static String get getNotifications => '$apiUrl/notifications';
  static String markNotificationRead(String id) => '$apiUrl/notifications/$id/read';
  static String get notificationSettings => '$apiUrl/notifications/settings';

  // ===== SUPPORT ENDPOINTS =====
  static String get getFaqs => '$apiUrl/support/faqs';
  static String get submitTicket => '$apiUrl/support/tickets';
  static String get getTickets => '$apiUrl/support/tickets';
  static String getTicket(String id) => '$apiUrl/support/tickets/$id';
  static String get chatSupport => '$apiUrl/support/chat';

  // ===== REFERRAL ENDPOINTS =====
  static String get getReferralCode => '$apiUrl/referral/code';
  static String get applyReferralCode => '$apiUrl/referral/apply';
  static String get getReferralHistory => '$apiUrl/referral/history';

  // ===== RATINGS ENDPOINTS =====
  static String get getMyRatings => '$apiUrl/ratings';
  static String submitRating(String tripId) => '$apiUrl/ratings/$tripId';

  // ===== SOCKET EVENTS =====
  // These are event names for WebSocket communication
  static const String socketConnect = 'connect';
  static const String socketDisconnect = 'disconnect';
  static const String socketRideRequest = 'ride:request';
  static const String socketRideAccepted = 'ride:accepted';
  static const String socketRideRejected = 'ride:rejected';
  static const String socketRideCancelled = 'ride:cancelled';
  static const String socketRideStarted = 'ride:started';
  static const String socketRideCompleted = 'ride:completed';
  static const String socketDriverLocation = 'driver:location';
  static const String socketDriverArrived = 'driver:arrived';
  static const String socketChatMessage = 'chat:message';
}

