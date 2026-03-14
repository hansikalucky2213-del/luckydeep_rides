import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'route_preview_screen.dart';
import 'choose_on_map_screen.dart';
import 'passenger_selection_screen.dart';
import 'saved_places_screen.dart';


class LocationSelectionScreen extends StatefulWidget {
  final String? selectedService;

  const LocationSelectionScreen({super.key, this.selectedService});

  @override
  State<LocationSelectionScreen> createState() => _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  static const String _googleApiKey = 'AIzaSyATuKJy1XaJXIXYZShE8lgt_iVuxH3Dh6Q';

  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropController = TextEditingController();
  final FocusNode _pickupFocusNode = FocusNode();
  final FocusNode _dropFocusNode = FocusNode();

  LatLng? _pickupLocation;
  LatLng? _dropLocation;
  String _pickupAddress = '';
  String _dropAddress = '';

  List<Map<String, dynamic>> _suggestions = [];
  Timer? _debounceTimer;
  String _sessionToken = '';

  // Saved/Favorite places
  List<Map<String, dynamic>> _savedPlaces = [];
  Set<String> _favoritePlaceIds = {};

  // Saved Routes (pickup + drop pairs)
  List<Map<String, dynamic>> _savedRoutes = [];

  // Track if current route was just saved
  bool _currentRouteJustSaved = false;

  // Passenger selection
  String _passengerSelection = 'For me';
  String _passengerName = '';
  String _passengerPhone = '';

  @override
  void initState() {
    super.initState();
    _generateSessionToken();
    _getCurrentLocationAsPickup();
    _loadSavedPlaces();
    _loadSavedRoutes();

    // Add listeners to rebuild UI when focus changes
    _pickupFocusNode.addListener(() {
      setState(() {});
    });
    _dropFocusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    _pickupFocusNode.dispose();
    _dropFocusNode.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocationAsPickup() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      try {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        final location = LatLng(position.latitude, position.longitude);

        // Get address from coordinates
        List<Placemark> placemarks = await placemarkFromCoordinates(
          location.latitude,
          location.longitude,
        );

        if (placemarks.isNotEmpty && mounted) {
          Placemark place = placemarks[0];
          setState(() {
            _pickupLocation = location;
            _pickupAddress = '${place.street}, ${place.locality}';
            _pickupController.text = _pickupAddress;
          });
        }
      } catch (e) {
        debugPrint('Error getting location: $e');
      }
    }
  }

  void _generateSessionToken() {
    // Generate unique session token for autocomplete - helps with billing and caching
    _sessionToken = DateTime.now().millisecondsSinceEpoch.toString();
  }

  // Load saved places from SharedPreferences
  Future<void> _loadSavedPlaces() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPlacesJson = prefs.getString('saved_places') ?? '[]';
      final List<dynamic> decodedPlaces = json.decode(savedPlacesJson);

      setState(() {
        _savedPlaces = decodedPlaces.cast<Map<String, dynamic>>().toList();
        _favoritePlaceIds = _savedPlaces.map((place) => place['place_id'] as String).toSet();
      });
    } catch (e) {
      debugPrint('Error loading saved places: $e');
    }
  }

  // Save places to SharedPreferences
  Future<void> _savePlacesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPlacesJson = json.encode(_savedPlaces);
      await prefs.setString('saved_places', savedPlacesJson);
    } catch (e) {
      debugPrint('Error saving places: $e');
    }
  }

  // Toggle favorite status of a place
  void _toggleFavorite(Map<String, dynamic> place) {
    setState(() {
      final placeId = place['place_id'];

      if (_favoritePlaceIds.contains(placeId)) {
        // Remove from favorites
        _favoritePlaceIds.remove(placeId);
        _savedPlaces.removeWhere((p) => p['place_id'] == placeId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Removed from favorites'),
            backgroundColor: Colors.orange[700],
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        // Add to favorites
        _favoritePlaceIds.add(placeId);
        _savedPlaces.add({
          'place_id': placeId,
          'description': place['description'],
          'main_text': place['main_text'],
          'secondary_text': place['secondary_text'],
          'saved_at': DateTime.now().toIso8601String(),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Added to favorites'),
            backgroundColor: Colors.green[700],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });

    // Save to storage
    _savePlacesToStorage();
  }

  // ===== SAVED ROUTES MANAGEMENT =====

  // Load saved routes from SharedPreferences
  Future<void> _loadSavedRoutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRoutesJson = prefs.getString('saved_routes') ?? '[]';
      final List<dynamic> decodedRoutes = json.decode(savedRoutesJson);

      setState(() {
        _savedRoutes = decodedRoutes.cast<Map<String, dynamic>>().toList();
      });
    } catch (e) {
      debugPrint('Error loading saved routes: $e');
    }
  }

  // Save routes to SharedPreferences
  Future<void> _saveRoutesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRoutesJson = json.encode(_savedRoutes);
      await prefs.setString('saved_routes', savedRoutesJson);
    } catch (e) {
      debugPrint('Error saving routes: $e');
    }
  }

  // Save current route (pickup + drop)
  Future<void> _saveCurrentRoute() async {
    if (_pickupLocation == null || _dropLocation == null ||
        _pickupAddress.isEmpty || _dropAddress.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both pickup and drop locations'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Check if route already exists
    final routeExists = _savedRoutes.any((route) =>
        route['pickup_address'] == _pickupAddress &&
        route['drop_address'] == _dropAddress);

    if (routeExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This route is already saved'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Calculate distance
    final distance = Geolocator.distanceBetween(
      _pickupLocation!.latitude,
      _pickupLocation!.longitude,
      _dropLocation!.latitude,
      _dropLocation!.longitude,
    );

    // Add route
    setState(() {
      _savedRoutes.insert(0, {
        'pickup_address': _pickupAddress,
        'drop_address': _dropAddress,
        'pickup_lat': _pickupLocation!.latitude,
        'pickup_lng': _pickupLocation!.longitude,
        'drop_lat': _dropLocation!.latitude,
        'drop_lng': _dropLocation!.longitude,
        'distance_meters': distance,
        'saved_at': DateTime.now().toIso8601String(),
      });
    });

    await _saveRoutesToStorage();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Route saved successfully! ✓'),
        backgroundColor: Colors.green[700],
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: () {
            // Scroll to top to see saved routes
            setState(() {
              _pickupFocusNode.unfocus();
              _dropFocusNode.unfocus();
            });
          },
        ),
      ),
    );
  }

  // Load a saved route into the form
  void _loadSavedRoute(Map<String, dynamic> route) {
    setState(() {
      _pickupAddress = route['pickup_address'];
      _dropAddress = route['drop_address'];
      _pickupLocation = LatLng(route['pickup_lat'], route['drop_lng']);
      _dropLocation = LatLng(route['drop_lat'], route['drop_lng']);
      _pickupController.text = _pickupAddress;
      _dropController.text = _dropAddress;

      // Clear suggestions
      _suggestions.clear();

      // Unfocus all fields
      _pickupFocusNode.unfocus();
      _dropFocusNode.unfocus();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Route loaded! Ready to find rides'),
        backgroundColor: Colors.blue[700],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Remove a saved route
  void _removeSavedRoute(int index) {
    setState(() {
      _savedRoutes.removeAt(index);
    });
    _saveRoutesToStorage();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Route removed'),
        backgroundColor: Colors.orange[700],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openMapSelection(bool isPickup) async {
    // Navigate to choose on map screen to select location
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChooseOnMapScreen(
          initialLocation: isPickup ? _pickupLocation : _dropLocation,
          isPickup: isPickup,
          title: isPickup ? 'Choose Pickup Location' : 'Choose Drop Location',
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        if (result['isPickup'] == true) {
          _pickupLocation = result['location'];
          _pickupAddress = result['address'] ?? 'Selected location';
          _pickupController.text = _pickupAddress;
        } else {
          _dropLocation = result['location'];
          _dropAddress = result['address'] ?? 'Selected location';
          _dropController.text = _dropAddress;
        }
      });
    }
  }

  void _openPassengerSelection() async {
    final result = await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const PassengerSelectionScreen(),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _passengerSelection = result['selection'] ?? 'For me';
        _passengerName = result['name'] ?? '';
        _passengerPhone = result['phone'] ?? '';
      });
    }
  }

  void _openSavedPlacesSheet() async {
    // Prepare current route if both locations are filled
    Map<String, dynamic>? currentRoute;
    if (_pickupLocation != null && _dropLocation != null &&
        _pickupAddress.isNotEmpty && _dropAddress.isNotEmpty) {
      final distance = Geolocator.distanceBetween(
        _pickupLocation!.latitude,
        _pickupLocation!.longitude,
        _dropLocation!.latitude,
        _dropLocation!.longitude,
      );

      currentRoute = {
        'pickup_address': _pickupAddress,
        'drop_address': _dropAddress,
        'pickup_lat': _pickupLocation!.latitude,
        'pickup_lng': _pickupLocation!.longitude,
        'drop_lat': _dropLocation!.latitude,
        'drop_lng': _dropLocation!.longitude,
        'distance_meters': distance,
        'saved_at': DateTime.now().toIso8601String(),
      };
    }

    final result = await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SavedPlacesScreen(
        savedRoutes: _savedRoutes,
        savedPlaces: _savedPlaces,
        currentRoute: currentRoute,
        onRoutesChanged: (updatedRoutes) {
          setState(() {
            _savedRoutes = updatedRoutes;
          });
          _saveRoutesToStorage();
        },
        onPlacesChanged: (updatedPlaces) {
          setState(() {
            _savedPlaces = updatedPlaces;
            _favoritePlaceIds = updatedPlaces.map((p) => p['place_id'] as String).toSet();
          });
          _savePlacesToStorage();
        },
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      if (result['type'] == 'route') {
        _loadSavedRoute(result['data']);
      } else if (result['type'] == 'place') {
        _selectPlace(result['data']['place_id'], result['data']['description']);
      }
    }
  }

  void _confirmAndProceed() {
    if (_pickupLocation != null && _dropLocation != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RoutePreviewScreen(
            pickupLocation: _pickupLocation!,
            dropLocation: _dropLocation!,
            pickupAddress: _pickupAddress,
            dropAddress: _dropAddress,
            selectedService: widget.selectedService, // Pass selected service
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both pickup and drop locations'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _dropFocusNode.hasFocus ? 'Drop' : 'Pickup',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: _openPassengerSelection,
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    _passengerSelection,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.keyboard_arrow_down, color: Colors.grey[700], size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Warning message
              Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[700],
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.info_outline,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              "Uh oh, we can't find you! Enter your pickup location for a smooth ride.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Location input fields container (Fixed)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Pickup field (Simple TextField)
                          Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.green, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _pickupController,
                                  focusNode: _pickupFocusNode,
                                  decoration: InputDecoration(
                                    hintText: 'Pickup location',
                                    hintStyle: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[500],
                                      fontWeight: FontWeight.w400,
                                    ),
                                    suffixIcon: _pickupController.text.isNotEmpty
                                        ? IconButton(
                                            icon: Icon(Icons.clear, color: Colors.grey[400], size: 20),
                                            onPressed: () {
                                              _pickupController.clear();
                                              setState(() {
                                                _pickupLocation = null;
                                                _pickupAddress = '';
                                                _suggestions.clear();
                                              });
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                                  ),
                                  onChanged: (value) {
                                    _onSearchChanged(value);
                                  },
                                ),
                              ),
                            ],
                          ),

                          // Connecting line
                          Container(
                            margin: const EdgeInsets.only(left: 28, top: 4, bottom: 4),
                            child: Row(
                              children: [
                                Container(width: 2, height: 20, color: Colors.grey[300]),
                              ],
                            ),
                          ),

                          // Drop field (Simple TextField)
                          Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.red, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _dropController,
                                  focusNode: _dropFocusNode,
                                  decoration: InputDecoration(
                                    hintText: 'Drop location',
                                    hintStyle: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[500],
                                      fontWeight: FontWeight.w400,
                                    ),
                                    suffixIcon: _dropController.text.isNotEmpty
                                        ? IconButton(
                                            icon: Icon(Icons.clear, color: Colors.grey[400], size: 20),
                                            onPressed: () {
                                              _dropController.clear();
                                              setState(() {
                                                _dropLocation = null;
                                                _dropAddress = '';
                                                _suggestions.clear();
                                              });
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                                  ),
                                  onChanged: (value) {
                                    _onSearchChanged(value);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Action buttons row
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // Determine which location to select based on focus
                                // If drop field is focused, select drop location, otherwise select pickup
                                bool isSelectingPickup = !_dropFocusNode.hasFocus;
                                _openMapSelection(isSelectingPickup);
                              },
                              icon: const Icon(Icons.location_searching, size: 20),
                              label: const Text('Select on map'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.black87,
                                side: BorderSide(color: Colors.grey[300]!),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: (_pickupLocation != null && _dropLocation != null &&
                                    _pickupAddress.isNotEmpty && _dropAddress.isNotEmpty &&
                                    !_currentRouteJustSaved)
                                // Show Save Route button when both locations are filled and not yet saved
                                ? ElevatedButton.icon(
                                    onPressed: () async {
                                      // Save route
                                      final distance = Geolocator.distanceBetween(
                                        _pickupLocation!.latitude,
                                        _pickupLocation!.longitude,
                                        _dropLocation!.latitude,
                                        _dropLocation!.longitude,
                                      );

                                      final newRoute = {
                                        'pickup_address': _pickupAddress,
                                        'drop_address': _dropAddress,
                                        'pickup_lat': _pickupLocation!.latitude,
                                        'pickup_lng': _pickupLocation!.longitude,
                                        'drop_lat': _dropLocation!.latitude,
                                        'drop_lng': _dropLocation!.longitude,
                                        'distance_meters': distance,
                                        'saved_at': DateTime.now().toIso8601String(),
                                      };

                                      // Check if route already exists
                                      final routeExists = _savedRoutes.any((route) =>
                                          route['pickup_address'] == _pickupAddress &&
                                          route['drop_address'] == _dropAddress);

                                      if (!routeExists) {
                                        setState(() {
                                          _savedRoutes.insert(0, newRoute);
                                          // Mark route as saved so button changes to "Saved"
                                          _currentRouteJustSaved = true;
                                        });
                                        await _saveRoutesToStorage();

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: const Text('✓ Route saved successfully!'),
                                            backgroundColor: Colors.green[700],
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      } else {
                                        setState(() {
                                          // Mark as saved even if duplicate
                                          _currentRouteJustSaved = true;
                                        });
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('This route is already saved'),
                                            backgroundColor: Colors.orange,
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.bookmark_add, size: 20),
                                    label: const Text('Save Route'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green[700],
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                  )
                                // Show Saved button when typing/searching or after route is saved
                                : OutlinedButton.icon(
                                    onPressed: _openSavedPlacesSheet,
                                    icon: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        const Icon(Icons.bookmark, size: 20),
                                        if ((_savedRoutes.length + _savedPlaces.length) > 0)
                                          Positioned(
                                            right: -8,
                                            top: -8,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              constraints: const BoxConstraints(
                                                minWidth: 16,
                                                minHeight: 16,
                                              ),
                                              child: Text(
                                                '${_savedRoutes.length + _savedPlaces.length}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    label: const Text('Saved'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.blue[700],
                                      side: BorderSide(color: Colors.blue[300]!),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable suggestions area
                    Expanded(
                      child: _buildContentArea(),
                    ),
                  ],
                ),
              ],
            ),
      // Confirm button at bottom
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _pickupLocation != null && _dropLocation != null
                  ? _confirmAndProceed
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC700),
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Confirm Locations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSearchChanged(String query) {
    // Cancel previous timer
    _debounceTimer?.cancel();

    // Reset saved flag when user types new location
    if (_currentRouteJustSaved) {
      setState(() {
        _currentRouteJustSaved = false;
      });
    }

    if (query.isEmpty) {
      setState(() {
        _suggestions.clear();
      });
      return;
    }

    // Set debounce timer
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _fetchPlaceSuggestions(query);
    });
  }

  Future<void> _fetchPlaceSuggestions(String input) async {
    if (input.isEmpty) return;

    // Generate new session token for each search session
    if (_sessionToken.isEmpty) {
      _generateSessionToken();
    }

    // NEW Places API (Autocomplete) - 200+ million places
    final url = Uri.parse('https://places.googleapis.com/v1/places:autocomplete');

    // Build request body with location biasing for better results
    final requestBody = <String, dynamic>{
      'input': input,
      'sessionToken': _sessionToken,
      'includedRegionCodes': ['IN'], // India
      'languageCode': 'en',
      'includeQueryPredictions': true, // Include free-text search predictions
    };

    // Add location bias if we have user's current location
    if (_pickupLocation != null) {
      requestBody['locationBias'] = {
        'circle': {
          'center': {
            'latitude': _pickupLocation!.latitude,
            'longitude': _pickupLocation!.longitude,
          },
          'radius': 50000.0, // 50km radius for local results
        }
      };

      // Add origin for distance calculations
      requestBody['origin'] = {
        'latitude': _pickupLocation!.latitude,
        'longitude': _pickupLocation!.longitude,
      };
    }

    try {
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
          setState(() {
            _suggestions = (data['suggestions'] as List).map((suggestion) {
              final placePrediction = suggestion['placePrediction'];
              if (placePrediction == null) return null;

              final structuredFormat = placePrediction['structuredFormat'] ?? {};
              final place = placePrediction['place'] ?? '';
              final distanceMeters = placePrediction['distanceMeters'];

              return {
                'place_id': place, // Format: places/ChIJ...
                'description': placePrediction['text']?['text'] ?? '',
                'main_text': structuredFormat['mainText']?['text'] ?? '',
                'secondary_text': structuredFormat['secondaryText']?['text'] ?? '',
                'distance': distanceMeters?.toDouble(),
              };
            }).where((item) => item != null).cast<Map<String, dynamic>>().toList();
          });
        }
      } else {
        debugPrint('Autocomplete Error: ${response.statusCode} - ${response.body}');
        // Reset session token on error
        _generateSessionToken();
      }
    } catch (e) {
      debugPrint('Error fetching suggestions: $e');
      _generateSessionToken();
    }
  }

  Future<void> _selectPlace(String placeId, String description) async {
    // NEW Places API (Get Place) - placeId is in format "places/ChIJ..."
    final url = Uri.parse('https://places.googleapis.com/v1/$placeId');

    try {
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
          final latLng = LatLng(location['latitude'], location['longitude']);
          final displayName = data['formattedAddress'] ?? data['displayName']?['text'] ?? description;

          setState(() {
            if (_pickupFocusNode.hasFocus) {
              _pickupLocation = latLng;
              _pickupAddress = displayName;
              _pickupController.text = displayName;
              _suggestions.clear();
              Future.delayed(const Duration(milliseconds: 100), () {
                _dropFocusNode.requestFocus();
              });
            } else {
              _dropLocation = latLng;
              _dropAddress = displayName;
              _dropController.text = displayName;
              _suggestions.clear();
              _dropFocusNode.unfocus();
            }
          });

          // Reset session token after successful selection (best practice)
          _generateSessionToken();
        }
      } else {
        debugPrint('Place Details Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error getting place details: $e');
    }
  }

  // Calculate distance between two coordinates (Haversine formula)
  double _calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  // Format distance string
  String _formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toStringAsFixed(0)} m';
    } else {
      double distanceInKm = distanceInMeters / 1000;
      return '${distanceInKm.toStringAsFixed(1)} km';
    }
  }

  Widget _buildSuggestionsList() {
    // Only show when one of the fields is focused and has suggestions
    if ((!_pickupFocusNode.hasFocus && !_dropFocusNode.hasFocus) || _suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        final distance = suggestion['distance'];
        final placeId = suggestion['place_id'];
        final isFavorite = _favoritePlaceIds.contains(placeId);

        return GestureDetector(
          onTap: () {
            _selectPlace(suggestion['place_id'], suggestion['description']);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                // Icon and distance column on the left
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.location_on, color: Colors.grey[600], size: 20),
                    ),
                    if (distance != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _formatDistance(distance),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestion['main_text'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (suggestion['secondary_text'].isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          suggestion['secondary_text'],
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Favorite icon button
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey[400],
                    size: 22,
                  ),
                  onPressed: () => _toggleFavorite(suggestion),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Build content area - show saved places or suggestions
  Widget _buildContentArea() {
    // Show suggestions if user is typing
    if (_suggestions.isNotEmpty && (_pickupFocusNode.hasFocus || _dropFocusNode.hasFocus)) {
      return _buildSuggestionsList();
    }

    // Show empty state when nothing to display
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Search for locations',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start typing to see suggestions',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build saved places list
  Widget _buildSavedPlacesList() {
    if (_savedPlaces.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_border, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'No saved places yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the heart icon on any location to save it for quick access',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: _savedPlaces.length + 1, // +1 for header
      itemBuilder: (context, index) {
        // Header
        if (index == 0) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Icon(Icons.favorite, color: Colors.red[400], size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Saved Places',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_savedPlaces.length} ${_savedPlaces.length == 1 ? 'place' : 'places'}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        final place = _savedPlaces[index - 1];

        return GestureDetector(
          onTap: () {
            _selectPlace(place['place_id'], place['description']);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.favorite, color: Colors.red[400], size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place['main_text'] ?? place['description'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (place['secondary_text'] != null && place['secondary_text'].isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          place['secondary_text'],
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Remove from favorites button
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: Colors.grey[400],
                  onPressed: () {
                    setState(() {
                      final placeId = place['place_id'];
                      _favoritePlaceIds.remove(placeId);
                      _savedPlaces.removeAt(index - 1);
                    });
                    _savePlacesToStorage();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Removed from favorites'),
                        backgroundColor: Colors.orange[700],
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}
