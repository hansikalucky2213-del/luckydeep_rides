/// App Routes - All route names in the app
class AppRoutes {
  // Prevent instantiation
  AppRoutes._();

  // ===== AUTH ROUTES =====
  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';

  // ===== MAIN ROUTES =====
  static const String main = '/main';
  static const String home = '/home';
  static const String services = '/services';
  static const String tripHistory = '/trip-history';
  static const String profile = '/profile';

  // ===== BOOKING ROUTES =====
  static const String locationSelection = '/location-selection';
  static const String chooseOnMap = '/choose-on-map';
  static const String routePreview = '/route-preview';
  static const String vehicleSelection = '/vehicle-selection';

  // ===== RIDE ROUTES =====
  static const String waitingForDriver = '/waiting-for-driver';
  static const String driverAssigned = '/driver-assigned';
  static const String rideInProgress = '/ride-in-progress';
  static const String rideCompleted = '/ride-completed';
  static const String driverRating = '/driver-rating';
  static const String cancelRide = '/cancel-ride';
  static const String driverCancelled = '/driver-cancelled';

  // ===== TRIP ROUTES =====
  static const String tripDetails = '/trip-details';
  static const String tripFilter = '/trip-filter';

  // ===== PROFILE ROUTES =====
  static const String editProfile = '/edit-profile';
  static const String wallet = '/wallet';
  static const String paymentMethods = '/payment-methods';
  static const String savedPlaces = '/saved-places';
  static const String savedPassengers = '/saved-passengers';
  static const String offersPromo = '/offers-promo';
  static const String helpSupport = '/help-support';
  static const String emergencySos = '/emergency-sos';
  static const String settings = '/settings';
  static const String about = '/about';

  // ===== UTILITY ROUTES =====
  static const String passengerSelection = '/passenger-selection';
  static const String dialogsDemo = '/dialogs-demo';
}

