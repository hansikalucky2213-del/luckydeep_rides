
Step 1) Project Overview 
LuckyDeep Rides is a Flutter-based passenger ride-booking app prototype inspired by Uber/Ola/Rapido flows.
It includes authentication, map-based pickup/drop selection, route preview with Google Directions API, vehicle selection, driver assignment simulation, in-ride tracking, ride completion, driver rating, wallet, offers, saved places/routes, passenger selection, SOS, and help/support modules.
 
Step 2) Main User Journey (end-to-end flow)
Splash + login state check (lib/screens/splash_screen.dart)
Phone login + OTP verification (lib/screens/login_screen.dart, lib/screens/otp_verification_screen.dart)
Main app with bottom tabs: Home, Services, History, Profile (lib/screens/main_screen.dart)
Select pickup/drop via search or map (lib/screens/location_selection_screen.dart, lib/screens/choose_on_map_screen.dart)
Route preview + distance/time + promo (lib/screens/route_preview_screen.dart)
Vehicle selection + fare estimation (lib/screens/vehicle_selection_screen.dart)
Waiting for driver -> driver assigned -> ride in progress (lib/screens/waiting_for_driver_screen.dart, lib/screens/driver_assigned_screen.dart, lib/screens/ride_in_progress_screen.dart)
Ride completed + rating + tip (lib/screens/ride_completed_screen.dart, lib/screens/driver_rating_screen.dart)
 
Step 3) Feature Highlights
Google Maps integration with markers and polylines (lib/screens/map_screen.dart)
Google Places autocomplete + place details (lib/services/location_service.dart)
Directions API route fetch + polyline decode (lib/services/location_service.dart, lib/screens/route_preview_screen.dart)
Local persistence using SharedPreferences for auth, saved places/routes, passengers, wallet, settings (lib/services/storage_service.dart, lib/services/auth_service.dart)
Promo/offer system and wallet UI (lib/screens/offers_promo_screen.dart, lib/screens/wallet_screen.dart)
Trip history, filtering, details (lib/screens/trip_history_screen.dart, lib/screens/trip_filter_screen.dart, lib/screens/trip_details_screen.dart)
Safety/support modules (lib/screens/emergency_sos_screen.dart, lib/screens/help_support_screen.dart)
Reusable UI components (lib/widgets/custom_dialogs.dart, lib/widgets/custom_button.dart, lib/widgets/custom_text_field.dart)

Step 4) Tech Stack
Flutter + Dart (SDK constraint ^3.10.1) (pubspec.yaml)
Maps/location: google_maps_flutter, geolocator, geocoding, google_places_flutter, flutter_polyline_points
Networking: http
Storage: shared_preferences
Permissions: permission_handler
Utilities: intl
Lints: flutter_lints (analysis_options.yaml)

Step 5) Architecture Snapshot
Entry point: lib/main.dart
Route constants + dynamic route generation: lib/routes/app_routes.dart, lib/routes/route_generator.dart
Domain models: lib/models/*.dart
Business/data services: lib/services/*.dart
App constants/themes/config: lib/utils/constants.dart, lib/config/*.dart
Feature screens: lib/screens/*.dart
Reusable UI: lib/widgets/*.dart

Step 6) Platform & Setup Notes for README
Android permissions + Google Maps key in manifest (android/app/src/main/AndroidManifest.xml)
iOS location permissions + GMSApiKey in plist (ios/Runner/Info.plist)
API setup docs already present:
GOOGLE_MAPS_API_SETUP.md
QUICK_SETUP.md
QUICK_DIRECTIONS_GUIDE.md
HOME_SCREEN_README.md

Step 7) Important GitHub Notes (should include)
Current maturity: UI-rich prototype / demo with many mock flows; backend endpoints are defined but not fully integrated (lib/config/api_endpoints.dart, lib/services/ride_service.dart comments).
Testing status: default Flutter counter test still exists and does not match current app flow (test/widget_test.dart).
Security warning: Google API key is hardcoded in multiple files:
lib/config/app_config.dart
lib/utils/constants.dart
android/app/src/main/AndroidManifest.xml
ios/Runner/Info.plist
For public GitHub, rotate/remove key and move to secure env/config strategy.

Step 8) Suggested “Project Structure” section for GitHub
lib/screens/ - all ride flow and account/support UI
lib/services/ - auth, storage, location, ride logic
lib/models/ - user/driver/trip/vehicle/location/payment/promo entities
lib/routes/ - centralized route names + generator
lib/widgets/ - reusable dialogs/buttons/inputs/cards
lib/utils/ - constants, validators, helpers, extensions
lib/config/ - app config, theme config, endpoint definitions
android/, ios/ - platform configuration and permissions

Step 9) short description
LuckyDeep Rides is a Flutter passenger ride-booking app prototype featuring OTP login,
map-based pickup/drop selection, Google Directions route preview, dynamic vehicle fare selection, 
simulated driver assignment, in-ride tracking, trip history, wallet, offers/promos, saved places/routes, and emergency support flows.
The project follows a modular structure with separate layers for screens, services, models, routes, and reusable widgets.
