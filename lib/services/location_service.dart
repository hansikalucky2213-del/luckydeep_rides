import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import '../utils/constants.dart';

/// Location Service - Handles all location-related operations
class LocationService {
  static const String _googleApiKey = AppConstants.googleMapsApiKey;

  // Cache for current location
  static LatLng? _cachedLocation;
  static DateTime? _cacheTime;
  static const Duration _cacheValidity = Duration(minutes: 5);

  // ===== PERMISSION =====

  /// Check and request location permission
  static Future<bool> checkAndRequestPermission() async {
    var status = await Permission.location.status;

    if (status.isDenied) {
      status = await Permission.location.request();
    }

    if (status.isPermanentlyDenied) {
      // Open app settings
      await openAppSettings();
      return false;
    }

    return status.isGranted;
  }

  /// Check if location service is enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // ===== GET LOCATION =====

  /// Get current location (with caching)
  static Future<LatLng?> getCurrentLocation({bool forceRefresh = false}) async {
    try {
      // Check cache first
      if (!forceRefresh && _cachedLocation != null && _cacheTime != null) {
        final elapsed = DateTime.now().difference(_cacheTime!);
        if (elapsed < _cacheValidity) {
          return _cachedLocation;
        }
      }

      // Check permission
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        debugPrint('Location permission denied');
        return null;
      }

      // Check if service is enabled
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location service disabled');
        return null;
      }

      // Get position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      _cachedLocation = LatLng(position.latitude, position.longitude);
      _cacheTime = DateTime.now();

      return _cachedLocation;
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return null;
    }
  }

  /// Get last known location (instant, no GPS wait)
  static Future<LatLng?> getLastKnownLocation() async {
    try {
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) return null;

      final position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        return LatLng(position.latitude, position.longitude);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting last known location: $e');
      return null;
    }
  }

  /// Get location instantly (last known + current in background)
  static Future<LatLng?> getInstantLocation() async {
    // First try last known
    final lastKnown = await getLastKnownLocation();
    if (lastKnown != null) {
      // Update cache in background
      getCurrentLocation(forceRefresh: true);
      return lastKnown;
    }

    // Fall back to current location
    return getCurrentLocation();
  }

  // ===== GEOCODING =====

  /// Get address from coordinates (reverse geocoding)
  static Future<String> getAddressFromCoordinates(LatLng location) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];
        final parts = <String>[];

        if (place.street != null && place.street!.isNotEmpty) {
          parts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          parts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          parts.add(place.locality!);
        }

        if (parts.isNotEmpty) {
          return parts.join(', ');
        }
      }
      return 'Unknown location';
    } catch (e) {
      debugPrint('Error getting address: $e');
      return 'Unknown location';
    }
  }

  /// Get coordinates from address (geocoding)
  static Future<LatLng?> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        return LatLng(locations[0].latitude, locations[0].longitude);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting coordinates: $e');
      return null;
    }
  }

  // ===== PLACES API =====

  /// Get place suggestions using New Places API
  static Future<List<PlaceSuggestion>> getPlaceSuggestions(
    String query, {
    LatLng? location,
    String sessionToken = '',
  }) async {
    if (query.isEmpty) return [];

    try {
      final url = Uri.parse('https://places.googleapis.com/v1/places:autocomplete');

      final requestBody = <String, dynamic>{
        'input': query,
        'includedRegionCodes': ['IN'],
        'languageCode': 'en',
        'includeQueryPredictions': true,
      };

      // Add location bias for better results
      if (location != null) {
        requestBody['locationBias'] = {
          'circle': {
            'center': {
              'latitude': location.latitude,
              'longitude': location.longitude,
            },
            'radius': 50000.0,
          }
        };
        requestBody['origin'] = {
          'latitude': location.latitude,
          'longitude': location.longitude,
        };
      }

      if (sessionToken.isNotEmpty) {
        requestBody['sessionToken'] = sessionToken;
      }

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _googleApiKey,
          'X-Goog-FieldMask': 'suggestions.placePrediction.place,suggestions.placePrediction.text,suggestions.placePrediction.structuredFormat,suggestions.placePrediction.distanceMeters',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['suggestions'] != null) {
          return (data['suggestions'] as List).map((suggestion) {
            final placePrediction = suggestion['placePrediction'];
            if (placePrediction == null) return null;

            final structuredFormat = placePrediction['structuredFormat'] ?? {};

            return PlaceSuggestion(
              placeId: placePrediction['place'] ?? '',
              description: placePrediction['text']?['text'] ?? '',
              mainText: structuredFormat['mainText']?['text'] ?? '',
              secondaryText: structuredFormat['secondaryText']?['text'] ?? '',
              distanceMeters: placePrediction['distanceMeters']?.toDouble(),
            );
          }).where((item) => item != null).cast<PlaceSuggestion>().toList();
        }
      } else {
        debugPrint('Places API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching suggestions: $e');
    }

    return [];
  }

  /// Get place details from place ID
  static Future<LocationModel?> getPlaceDetails(String placeId) async {
    try {
      // placeId format: places/ChIJ...
      final url = Uri.parse('https://places.googleapis.com/v1/$placeId');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _googleApiKey,
          'X-Goog-FieldMask': 'location,displayName,formattedAddress',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['location'] != null) {
          final location = data['location'];
          return LocationModel(
            latitude: location['latitude'],
            longitude: location['longitude'],
            address: data['formattedAddress'] ?? data['displayName']?['text'] ?? '',
            placeId: placeId,
            mainText: data['displayName']?['text'],
          );
        }
      } else {
        debugPrint('Place Details Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting place details: $e');
    }

    return null;
  }

  // ===== DIRECTIONS API =====

  /// Get directions between two points
  static Future<DirectionsResult?> getDirections(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final originStr = '${origin.latitude},${origin.longitude}';
      final destinationStr = '${destination.latitude},${destination.longitude}';

      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=$originStr'
        '&destination=$destinationStr'
        '&key=$_googleApiKey'
        '&mode=driving'
        '&alternatives=false',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          final route = data['routes'][0];
          final leg = route['legs'][0];

          return DirectionsResult(
            distanceMeters: leg['distance']['value'],
            distanceText: leg['distance']['text'],
            durationSeconds: leg['duration']['value'],
            durationText: leg['duration']['text'],
            polylinePoints: route['overview_polyline']['points'],
          );
        }
      }
    } catch (e) {
      debugPrint('Error getting directions: $e');
    }

    return null;
  }

  /// Decode polyline from Google Directions API
  static List<LatLng> decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return points;
  }

  // ===== DISTANCE CALCULATION =====

  /// Calculate distance between two points (in meters)
  static double calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  /// Format distance for display
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  // ===== LOCATION STREAM =====

  /// Start listening to location updates
  static Stream<LatLng> startLocationUpdates({
    int distanceFilter = 10,
  }) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
      ),
    ).map((position) => LatLng(position.latitude, position.longitude));
  }

  /// Generate session token for autocomplete
  static String generateSessionToken() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}

/// Directions Result
class DirectionsResult {
  final int distanceMeters;
  final String distanceText;
  final int durationSeconds;
  final String durationText;
  final String polylinePoints;

  DirectionsResult({
    required this.distanceMeters,
    required this.distanceText,
    required this.durationSeconds,
    required this.durationText,
    required this.polylinePoints,
  });

  /// Get distance in km
  double get distanceKm => distanceMeters / 1000;

  /// Get duration in minutes
  int get durationMinutes => (durationSeconds / 60).round();

  /// Get decoded polyline
  List<LatLng> get decodedPolyline => LocationService.decodePolyline(polylinePoints);
}

