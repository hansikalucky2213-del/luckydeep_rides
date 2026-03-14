import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'app_routes.dart';

// Import all screens
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/otp_verification_screen.dart';
import '../screens/main_screen.dart';
import '../screens/home_screen.dart';
import '../screens/services_screen.dart';
import '../screens/trip_history_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/location_selection_screen.dart';
import '../screens/choose_on_map_screen.dart';
import '../screens/route_preview_screen.dart';
import '../screens/vehicle_selection_screen.dart';
import '../screens/waiting_for_driver_screen.dart';
import '../screens/driver_assigned_screen.dart';
import '../screens/ride_in_progress_screen.dart';
import '../screens/ride_completed_screen.dart';
import '../screens/driver_rating_screen.dart';
import '../screens/cancel_ride_screen.dart';
import '../screens/driver_cancelled_screen.dart';
import '../screens/trip_details_screen.dart';
import '../screens/trip_filter_screen.dart';
import '../screens/wallet_screen.dart';
import '../screens/saved_places_screen.dart';
import '../screens/passenger_selection_screen.dart';
import '../screens/offers_promo_screen.dart';
import '../screens/help_support_screen.dart';
import '../screens/emergency_sos_screen.dart';
import '../screens/dialogs_demo_screen.dart';

/// Route Generator - Generates routes dynamically based on route name
class RouteGenerator {
  // Prevent instantiation
  RouteGenerator._();

  /// Generate route based on route settings
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Get arguments if any
    final args = settings.arguments;

    switch (settings.name) {
      // ===== AUTH ROUTES =====
      case AppRoutes.splash:
        return _buildRoute(const SplashScreen(), settings);

      case AppRoutes.login:
        return _buildRoute(const LoginScreen(), settings);

      case AppRoutes.otp:
        if (args is Map<String, String>) {
          return _buildRoute(
            OtpVerificationScreen(
              phoneNumber: args['phone'] ?? '',
              countryCode: args['countryCode'] ?? '+91',
            ),
            settings,
          );
        }
        return _errorRoute('Missing phone number for OTP screen');

      // ===== MAIN ROUTES =====
      case AppRoutes.main:
      case AppRoutes.home:
        return _buildRoute(const MainScreen(), settings);

      case AppRoutes.services:
        return _buildRoute(const ServicesScreen(), settings);

      case AppRoutes.tripHistory:
        return _buildRoute(const TripHistoryScreen(), settings);

      case AppRoutes.profile:
        return _buildRoute(const ProfileScreen(), settings);

      // ===== BOOKING ROUTES =====
      case AppRoutes.locationSelection:
        final selectedService = args is Map ? args['selectedService'] : null;
        return _buildRoute(
          LocationSelectionScreen(selectedService: selectedService),
          settings,
        );

      case AppRoutes.chooseOnMap:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            ChooseOnMapScreen(
              initialLocation: args['initialLocation'] as LatLng?,
              isPickup: args['isPickup'] ?? true,
              title: args['title'] ?? 'Choose Location',
            ),
            settings,
          );
        }
        return _buildRoute(
          const ChooseOnMapScreen(
            isPickup: true,
            title: 'Choose Location',
          ),
          settings,
        );

      case AppRoutes.routePreview:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            RoutePreviewScreen(
              pickupLocation: args['pickupLocation'] as LatLng,
              dropLocation: args['dropLocation'] as LatLng,
              pickupAddress: args['pickupAddress'] ?? '',
              dropAddress: args['dropAddress'] ?? '',
              selectedService: args['selectedService'],
            ),
            settings,
          );
        }
        return _errorRoute('Missing location data for route preview');

      case AppRoutes.vehicleSelection:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            VehicleSelectionScreen(
              pickupLocation: args['pickupLocation'] as LatLng,
              dropLocation: args['dropLocation'] as LatLng,
              pickupAddress: args['pickupAddress'] ?? '',
              dropAddress: args['dropAddress'] ?? '',
              distance: args['distance'] ?? '',
              duration: args['duration'] ?? '',
              distanceInKm: args['distanceInKm'] ?? 0.0,
              selectedService: args['selectedService'],
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for vehicle selection');

      // ===== RIDE ROUTES =====
      case AppRoutes.waitingForDriver:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            WaitingForDriverScreen(
              pickupLocation: args['pickupLocation'] as LatLng,
              dropLocation: args['dropLocation'] as LatLng,
              pickupAddress: args['pickupAddress'] ?? '',
              dropAddress: args['dropAddress'] ?? '',
              vehicleName: args['vehicleName'] ?? '',
              distance: args['distance'] ?? '',
              duration: args['duration'] ?? '',
              price: args['price'] ?? 0,
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for waiting screen');

      case AppRoutes.driverAssigned:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            DriverAssignedScreen(
              pickupLocation: args['pickupLocation'] as LatLng,
              dropLocation: args['dropLocation'] as LatLng,
              pickupAddress: args['pickupAddress'] ?? '',
              dropAddress: args['dropAddress'] ?? '',
              vehicleName: args['vehicleName'] ?? '',
              distance: args['distance'] ?? '',
              duration: args['duration'] ?? '',
              price: args['price'] ?? 0,
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for driver assigned screen');

      case AppRoutes.rideInProgress:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            RideInProgressScreen(
              pickupLocation: args['pickupLocation'] as LatLng,
              dropLocation: args['dropLocation'] as LatLng,
              pickupAddress: args['pickupAddress'] ?? '',
              dropAddress: args['dropAddress'] ?? '',
              vehicleName: args['vehicleName'] ?? '',
              distance: args['distance'] ?? '',
              duration: args['duration'] ?? '',
              price: args['price'] ?? 0,
              driverName: args['driverName'] ?? '',
              driverRating: args['driverRating'] ?? '4.5',
              vehicleNumber: args['vehicleNumber'] ?? '',
              driverPhone: args['driverPhone'] ?? '',
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for ride in progress screen');

      case AppRoutes.rideCompleted:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            RideCompletedScreen(
              pickupLocation: args['pickupLocation'] as LatLng,
              dropLocation: args['dropLocation'] as LatLng,
              pickupAddress: args['pickupAddress'] ?? '',
              dropAddress: args['dropAddress'] ?? '',
              vehicleName: args['vehicleName'] ?? '',
              distance: args['distance'] ?? '',
              duration: args['duration'] ?? '',
              price: args['price'] ?? 0,
              driverName: args['driverName'] ?? '',
              driverRating: args['driverRating'] ?? '4.5',
              vehicleNumber: args['vehicleNumber'] ?? '',
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for ride completed screen');

      case AppRoutes.driverRating:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            DriverRatingScreen(
              driverName: args['driverName'] ?? '',
              driverRating: args['driverRating'] ?? '4.5',
              vehicleNumber: args['vehicleNumber'] ?? '',
              tripAmount: args['tripAmount'] ?? 0,
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for rating screen');

      case AppRoutes.cancelRide:
        if (args is Map<String, dynamic>) {
          return _buildDialogRoute(
            CancelRideScreen(
              onCancelConfirmed: args['onCancelConfirmed'] ?? () {},
              showCancellationFee: args['showCancellationFee'] ?? false,
              cancellationFee: args['cancellationFee'],
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for cancel ride screen');

      case AppRoutes.driverCancelled:
        if (args is Map<String, dynamic>) {
          return _buildDialogRoute(
            DriverCancelledScreen(
              cancellationReason: args['reason'],
              onFindAnotherDriver: args['onFindAnotherDriver'] ?? () {},
              onCancelBooking: args['onCancelBooking'] ?? () {},
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for driver cancelled screen');

      // ===== TRIP ROUTES =====
      case AppRoutes.tripDetails:
        if (args is Map<String, dynamic>) {
          return _buildRoute(TripDetailsScreen(trip: args), settings);
        }
        return _errorRoute('Missing trip data');

      case AppRoutes.tripFilter:
        return _buildBottomSheetRoute(
          TripFilterScreen(
            initialFromDate: args is Map ? args['fromDate'] : null,
            initialToDate: args is Map ? args['toDate'] : null,
          ),
          settings,
        );

      // ===== PROFILE ROUTES =====
      case AppRoutes.wallet:
        return _buildRoute(const WalletScreen(), settings);

      case AppRoutes.savedPlaces:
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            SavedPlacesScreen(
              savedRoutes: args['savedRoutes'] ?? [],
              savedPlaces: args['savedPlaces'] ?? [],
              onRoutesChanged: args['onRoutesChanged'] ?? (_) {},
              onPlacesChanged: args['onPlacesChanged'] ?? (_) {},
              currentRoute: args['currentRoute'],
            ),
            settings,
          );
        }
        return _errorRoute('Missing data for saved places');

      case AppRoutes.passengerSelection:
        return _buildBottomSheetRoute(
          PassengerSelectionScreen(
            currentSelection: args is String ? args : 'For me',
          ),
          settings,
        );

      case AppRoutes.offersPromo:
        return _buildRoute(
          OffersPromoScreen(
            onPromoApplied: args is Function ? args as Function(String, int) : null,
          ),
          settings,
        );

      case AppRoutes.helpSupport:
        return _buildRoute(const HelpSupportScreen(), settings);

      case AppRoutes.emergencySos:
        return _buildRoute(const EmergencySosScreen(), settings);

      case AppRoutes.dialogsDemo:
        return _buildRoute(const DialogsDemoScreen(), settings);

      // ===== DEFAULT =====
      default:
        return _errorRoute('No route defined for ${settings.name}');
    }
  }

  /// Build standard MaterialPageRoute
  static MaterialPageRoute<T> _buildRoute<T>(Widget page, RouteSettings settings) {
    return MaterialPageRoute<T>(
      builder: (_) => page,
      settings: settings,
    );
  }

  /// Build dialog route
  static MaterialPageRoute<T> _buildDialogRoute<T>(Widget dialog, RouteSettings settings) {
    return MaterialPageRoute<T>(
      builder: (_) => dialog,
      settings: settings,
      fullscreenDialog: true,
    );
  }

  /// Build bottom sheet route
  static PageRouteBuilder<T> _buildBottomSheetRoute<T>(Widget sheet, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      opaque: false,
      barrierColor: Colors.black54,
      barrierDismissible: true,
      pageBuilder: (context, animation, secondaryAnimation) => sheet,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          )),
          child: child,
        );
      },
    );
  }

  /// Build error route for undefined routes
  static MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.red,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

