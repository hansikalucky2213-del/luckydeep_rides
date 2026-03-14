# LuckyDeep Rides - Home Screen Documentation

## Overview
The home screen is the main interface of your taxi booking app, designed with a modern UI/UX similar to popular ride-hailing apps like Uber, Ola, and Rapido.

## Features Implemented

### 1. **Google Maps Integration**
- Full-screen interactive Google Maps
- Real-time user location tracking
- Smooth camera animations
- Custom markers for pickup and drop locations
- My Location button for quick navigation

### 2. **Top Navigation Bar**
- **Menu Button**: Access to user profile, settings, and app features
- **SOS Button**: Emergency assistance with red highlight
- **Offers Button**: View available promotions and discounts
- Gradient overlay for better visibility
- Floating design with shadows

### 3. **Bottom Sheet Interface**

#### Collapsed State (Default View)
- Draggable handle bar for intuitive interaction
- Search bar with "Where would you like to go?" prompt
- Quick action buttons:
  - **Work**: Navigate to saved work location
  - **Home**: Navigate to saved home location
  - **Saved**: Access saved favorite places
  - **Schedule**: Book rides for later

#### Expanded State (Search View)
- **Header**: "Book Your Ride" title with close button
- **Pickup Location Field**: 
  - Green circular indicator
  - Current location auto-fill
  - GPS button for location accuracy
- **Drop Location Field**:
  - Red square indicator
  - Search functionality
  - Add button for multiple stops
- **Recent Searches**: Quick access to previously searched locations
- **Ride Type Selection**: Horizontal scrollable cards

### 4. **Ride Types**
Four different vehicle categories:

1. **Mini** (₹120, 2 min, 4 seats)
   - Affordable, compact rides
   - Perfect for solo or couple rides

2. **Sedan** (₹180, 3 min, 4 seats)
   - Comfortable sedans
   - Great for business trips

3. **SUV** (₹250, 4 min, 6 seats)
   - Spacious SUVs
   - Ideal for group travel

4. **Auto** (₹50, 1 min, 3 seats)
   - Quick & economical
   - Best for short distances

Each ride card displays:
- Vehicle icon
- Estimated arrival time
- Vehicle name and description
- Price estimate
- Passenger capacity
- Selection state (black for selected, white for unselected)

### 5. **Book Ride Button**
- Full-width prominent button
- Black background with white text
- Located at bottom of expanded view
- Ready to confirm booking

## Design Elements

### Color Scheme
- **Primary Actions**: Black (#000000)
- **Success/Pickup**: Green (#4CAF50)
- **Danger/Drop**: Red (#F44336)
- **Emergency**: Red (#FF0000)
- **Offers**: Orange (#FF9800)
- **Location**: Blue (#2196F3)
- **Background**: White with subtle grays

### Typography
- **Headers**: Bold, 20px
- **Section Titles**: Bold, 16px
- **Body Text**: Medium, 14-16px
- **Descriptions**: Regular, 12px
- **Prices**: Bold, 18px

### Animations
- Smooth bottom sheet expansion/collapse (300ms)
- Fade animations for overlays
- Button press feedback
- Map camera transitions

### Shadows & Elevation
- Subtle shadows on floating elements
- 8px blur radius for cards
- 2px offset for depth
- Consistent elevation hierarchy

## Required Permissions

### Android (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
```

### iOS (Info.plist)
- NSLocationWhenInUseUsageDescription
- NSLocationAlwaysAndWhenInUseUsageDescription
- NSLocationAlwaysUsageDescription

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Google Maps API

#### For Android:
1. Get your API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Open `android/app/src/main/AndroidManifest.xml`
3. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your actual API key

#### For iOS:
1. Open `ios/Runner/Info.plist`
2. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your actual API key

### 3. Enable Required APIs
In Google Cloud Console, enable:
- Maps SDK for Android
- Maps SDK for iOS
- Geolocation API
- Places API
- Directions API

## Usage

### Navigation to Home Screen
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const HomeScreen()),
);
```

### Key Functionalities

#### Get Current Location
```dart
_getCurrentLocation() // Automatically called on init
```

#### Toggle Search View
```dart
_toggleSearch() // Expands/collapses bottom sheet
```

#### Select Ride Type
```dart
// Tap on any ride card to select
setState(() {
  _selectedRideType = ride['name'];
});
```

## Customization Options

### 1. Change Default Location
Modify initial camera position in `GoogleMap` widget:
```dart
initialCameraPosition: CameraPosition(
  target: const LatLng(YOUR_LAT, YOUR_LNG),
  zoom: 14.0,
),
```

### 2. Add More Ride Types
Extend the `_rideTypes` list:
```dart
{
  'name': 'Premium',
  'icon': Icons.car_rental,
  'price': '₹300',
  'time': '5 min',
  'capacity': '4',
  'description': 'Luxury vehicles'
}
```

### 3. Modify Quick Actions
Add or remove quick action buttons in `_buildCollapsedView()`:
```dart
_buildQuickAction(Icons.airport_shuttle, 'Airport', () {}),
```

### 4. Customize Colors
Update color values throughout the widget:
```dart
color: const Color(0xFFFFC700), // Your brand color
```

## Best Practices

1. **Location Permissions**: Always request permissions before accessing location
2. **Error Handling**: Implement proper error handling for location services
3. **Loading States**: Show loading indicators during map initialization
4. **Network Checks**: Verify internet connectivity before making API calls
5. **User Feedback**: Provide clear feedback for all user actions

## Future Enhancements

### Planned Features:
- [ ] Real-time driver tracking
- [ ] Fare estimation calculator
- [ ] Multi-stop route support
- [ ] Ride scheduling with date/time picker
- [ ] Payment method selection
- [ ] Ride history
- [ ] Rating and feedback system
- [ ] Promo code application
- [ ] Share ride details
- [ ] Live chat with driver
- [ ] Ride splitting functionality

### UI Improvements:
- [ ] Dark mode support
- [ ] Custom map styles
- [ ] Animated markers
- [ ] Route polylines
- [ ] Traffic layer
- [ ] 3D building view
- [ ] Street view integration

## Troubleshooting

### Map Not Showing
- Verify API key is correctly set
- Check if required APIs are enabled in Google Cloud Console
- Ensure INTERNET permission is granted

### Location Not Working
- Check location permissions in device settings
- Verify location services are enabled
- Test on physical device (emulators may have issues)

### Build Errors
```bash
flutter clean
flutter pub get
flutter run
```

## Dependencies Used

```yaml
google_maps_flutter: ^2.5.0    # Google Maps integration
geolocator: ^10.1.0            # Location services
geocoding: ^2.1.1              # Address conversion
permission_handler: ^11.0.1    # Permission management
flutter_polyline_points: ^2.0.0 # Route drawing
intl: ^0.19.0                  # Date and currency formatting
```

## Support

For issues or questions:
- Check Flutter documentation: https://flutter.dev/docs
- Google Maps Flutter plugin: https://pub.dev/packages/google_maps_flutter
- Geolocator documentation: https://pub.dev/packages/geolocator

## License
This project is part of LuckyDeep Rides taxi booking application.

---

**Note**: Remember to keep your Google Maps API key secure and never commit it to version control. Use environment variables or secure configuration files in production.

