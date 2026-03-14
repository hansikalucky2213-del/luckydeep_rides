import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class ChooseOnMapScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final bool isPickup;
  final String title;

  const ChooseOnMapScreen({
    super.key,
    this.initialLocation,
    required this.isPickup,
    required this.title,
  });

  @override
  State<ChooseOnMapScreen> createState() => _ChooseOnMapScreenState();
}

class _ChooseOnMapScreenState extends State<ChooseOnMapScreen> {
  static const String _googleApiKey = 'AIzaSyATuKJy1XaJXIXYZShE8lgt_iVuxH3Dh6Q';
  static const LatLng _fallbackPosition = LatLng(28.6139, 77.2090); // New Delhi fallback

  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  bool _isLoadingLocation = true;
  bool _hasLocationPermission = false;
  Set<Marker> _markers = {};
  LatLng? _selectedLocation;
  String? _selectedAddress;
  bool _isLoadingAddress = false;
  LatLng? _centerPosition;

  // For autocomplete search
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<Map<String, dynamic>> _suggestions = [];
  bool _showSearchOverlay = false;
  Timer? _debounceTimer;

  // Uber/Rapido style map styling
  static const String _mapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#f5f5f5"
        }
      ]
    },
    {
      "elementType": "labels.icon",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#616161"
        }
      ]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [
        {
          "color": "#f5f5f5"
        }
      ]
    },
    {
      "featureType": "administrative.land_parcel",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#bdbdbd"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#eeeeee"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#757575"
        }
      ]
    },
    {
      "featureType": "poi.park",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#e5e5e5"
        }
      ]
    },
    {
      "featureType": "poi.park",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#9e9e9e"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#ffffff"
        }
      ]
    },
    {
      "featureType": "road.arterial",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#757575"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#dadada"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#616161"
        }
      ]
    },
    {
      "featureType": "road.local",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#9e9e9e"
        }
      ]
    },
    {
      "featureType": "transit.line",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#e5e5e5"
        }
      ]
    },
    {
      "featureType": "transit.station",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#eeeeee"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#c9c9c9"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#9e9e9e"
        }
      ]
    }
  ]
  ''';

  @override
  void initState() {
    super.initState();
    _getInstantLocation();

    // Initialize selected location
    if (widget.initialLocation != null) {
      _selectedLocation = widget.initialLocation;
      _centerPosition = widget.initialLocation;
      _getAddressFromLatLng(widget.initialLocation!);
    }

    // Add listener for search focus
    _searchFocusNode.addListener(() {
      setState(() {
        _showSearchOverlay = _searchFocusNode.hasFocus;
      });
    });
  }

  // Get location instantly using last known position
  Future<void> _getInstantLocation() async {
    try {
      var status = await Permission.location.status;
      if (!status.isGranted) {
        status = await Permission.location.request();
      }

      _hasLocationPermission = status.isGranted;

      if (status.isGranted) {
        // First, try to get last known position (instant)
        Position? lastPosition = await Geolocator.getLastKnownPosition();

        if (lastPosition != null) {
          setState(() {
            _currentPosition = LatLng(lastPosition.latitude, lastPosition.longitude);
            _markers.add(
              Marker(
                markerId: const MarkerId('current_location'),
                position: _currentPosition!,
                infoWindow: const InfoWindow(title: 'Your Location'),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
              ),
            );
          });
        }

        // Then get precise location in background
        _getCurrentLocation();
      } else {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      _getCurrentLocation();
    }
  }

  // Get precise GPS location
  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      // Update marker
      _markers.removeWhere((m) => m.markerId.value == 'current_location');
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: _currentPosition!,
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );

      // Animate to current location if no initial location
      if (widget.initialLocation == null && _mapController != null) {
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: _currentPosition!,
              zoom: 15.0,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  // Zoom in
  Future<void> _zoomIn() async {
    final currentZoom = await _mapController?.getZoomLevel() ?? 15.0;
    _mapController?.animateCamera(
      CameraUpdate.zoomTo(currentZoom + 1),
    );
  }

  // Zoom out
  Future<void> _zoomOut() async {
    final currentZoom = await _mapController?.getZoomLevel() ?? 15.0;
    _mapController?.animateCamera(
      CameraUpdate.zoomTo(currentZoom - 1),
    );
  }

  // Center on current location
  void _centerOnCurrentLocation() {
    if (_currentPosition != null) {
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentPosition!,
            zoom: 15.0,
          ),
        ),
      );
    }
  }

  // Handle map camera movement (for draggable pin)
  void _onCameraMove(CameraPosition position) {
    setState(() {
      _centerPosition = position.target;
    });
  }

  // Handle map camera idle (when dragging stops)
  void _onCameraIdle() async {
    if (_centerPosition == null) return;

    setState(() {
      _selectedLocation = _centerPosition;
      _isLoadingAddress = true;
    });

    // Get address for the center position
    await _getAddressFromLatLng(_centerPosition!);

    setState(() {
      _isLoadingAddress = false;
    });
  }

  // Get address from coordinates
  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];
        final address = '${place.street}, ${place.locality}';
        setState(() {
          _selectedAddress = address;
          _searchController.text = address;
        });
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
      setState(() {
        _selectedAddress = 'Selected location';
        _searchController.text = 'Selected location';
      });
    }
  }

  // Confirm selected location
  void _confirmSelectedLocation() {
    if (_selectedLocation != null) {
      Navigator.pop(context, {
        'location': _selectedLocation,
        'address': _selectedAddress ?? 'Selected location',
        'isPickup': widget.isPickup,
      });
    }
  }

  // Search changed handler with debounce
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() {
        _suggestions.clear();
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _fetchPlaceSuggestions(query);
    });
  }

  // Fetch place suggestions from Google Places API (New)
  Future<void> _fetchPlaceSuggestions(String input) async {
    if (input.isEmpty) return;

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json?'
      'input=$input&'
      'language=en&'
      'components=country:in&'
      'types=geocode|establishment&'
      'key=$_googleApiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          setState(() {
            _suggestions = (data['predictions'] as List).map((prediction) {
              return {
                'place_id': prediction['place_id'],
                'description': prediction['description'],
                'main_text': prediction['structured_formatting']['main_text'],
                'secondary_text': prediction['structured_formatting']['secondary_text'] ?? '',
              };
            }).toList();
          });
        } else if (data['status'] == 'ZERO_RESULTS') {
          setState(() {
            _suggestions.clear();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching suggestions: $e');
    }
  }

  // Select a place from suggestions
  Future<void> _selectPlace(String placeId, String description) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/details/json?'
      'place_id=$placeId&'
      'fields=geometry,formatted_address,name,address_components&'
      'key=$_googleApiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          final latLng = LatLng(location['lat'], location['lng']);
          final formattedAddress = data['result']['formatted_address'] ?? description;

          setState(() {
            _selectedLocation = latLng;
            _selectedAddress = formattedAddress;
            _searchController.text = formattedAddress;
            _suggestions.clear();
            _showSearchOverlay = false;
          });

          // Unfocus search field and move camera to selected location
          _searchFocusNode.unfocus();
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: latLng,
                zoom: 15.0,
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error getting place details: $e');
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialTarget = _selectedLocation ?? _currentPosition ?? _fallbackPosition;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Google Map with styling
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: initialTarget,
              zoom: 15.0,
            ),
            style: _mapStyle,
            markers: _markers,
            myLocationEnabled: _hasLocationPermission,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
            compassEnabled: true,
            rotateGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            zoomGesturesEnabled: true,
            liteModeEnabled: false,
            mapToolbarEnabled: false,
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
          ),

          // Small loading indicator
          if (_isLoadingLocation)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ),
              ),
            ),

          if (!_isLoadingLocation && !_hasLocationPermission)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Location permission denied. You can still choose on map.',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Center pin for location selection (draggable)
          Center(
            child: Icon(
              widget.isPickup ? Icons.radio_button_checked : Icons.location_on,
              color: widget.isPickup ? Colors.green : Colors.red,
              size: 48,
              shadows: const [
                Shadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),

          // Zoom Controls (Right side)
          Positioned(
            right: 16,
            bottom: 300,
            child: Column(
              children: [
                _buildMapControlButton(
                  icon: Icons.add,
                  onPressed: _zoomIn,
                ),
                const SizedBox(height: 8),
                _buildMapControlButton(
                  icon: Icons.remove,
                  onPressed: _zoomOut,
                ),
              ],
            ),
          ),

          // Center Location Button
          Positioned(
            right: 16,
            bottom: 240,
            child: _buildMapControlButton(
              icon: Icons.my_location,
              onPressed: _centerOnCurrentLocation,
              color: const Color(0xFFFFC700),
            ),
          ),

          // Bottom sheet for location selection
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.isPickup ? 'Set your pickup spot' : 'Set your destination',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Subtitle
                      const Text(
                        'Drag map to move pin',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Search field with autocomplete
                      GestureDetector(
                        onTap: () {
                          _searchFocusNode.requestFocus();
                          if (_selectedAddress != null && _searchController.text.isEmpty) {
                            _searchController.text = _selectedAddress!;
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.isPickup ? Icons.radio_button_checked : Icons.location_on,
                                color: widget.isPickup ? Colors.green : Colors.red,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _isLoadingAddress
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : TextField(
                                        controller: _searchController,
                                        focusNode: _searchFocusNode,
                                        decoration: InputDecoration(
                                          hintText: 'Search location',
                                          hintStyle: TextStyle(
                                            fontSize: 15,
                                            color: Colors.grey[500],
                                          ),
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black87,
                                        ),
                                        onChanged: _onSearchChanged,
                                        onTap: () {
                                          if (_selectedAddress != null && _searchController.text.isEmpty) {
                                            _searchController.text = _selectedAddress!;
                                          }
                                        },
                                      ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _searchController.text.isNotEmpty
                                    ? () {
                                        setState(() {
                                          _searchController.clear();
                                          _suggestions.clear();
                                        });
                                        // Keep focus so user can type immediately
                                        _searchFocusNode.requestFocus();
                                      }
                                    : null,
                                child: Icon(
                                  _searchController.text.isNotEmpty ? Icons.clear : Icons.search,
                                  color: Colors.grey[600],
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Confirm button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _selectedLocation != null ? _confirmSelectedLocation : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            widget.isPickup ? 'Confirm pickup' : 'Search destination',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Autocomplete suggestions overlay
          if (_showSearchOverlay && _suggestions.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 210,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 300),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = _suggestions[index];
                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on,
                          color: Colors.grey[600],
                          size: 20,
                        ),
                      ),
                      title: Text(
                        suggestion['main_text'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: suggestion['secondary_text'].isNotEmpty
                          ? Text(
                              suggestion['secondary_text'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            )
                          : null,
                      onTap: () {
                        _selectPlace(
                          suggestion['place_id'],
                          suggestion['description'],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Build map control button widget
  Widget _buildMapControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color ?? Colors.black87,
            size: 24,
          ),
        ),
      ),
    );
  }
}
