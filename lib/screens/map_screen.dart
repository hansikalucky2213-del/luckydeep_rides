import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';

class MapScreen extends StatefulWidget {
  final LatLng? pickupLocation;
  final LatLng? dropLocation;
  final bool isSelectingLocation; // New parameter to enable location selection
  final String? selectingFor; // "pickup" or "drop"
  final Set<Polyline>? polylines; // Polylines for route

  const MapScreen({
    super.key,
    this.pickupLocation,
    this.dropLocation,
    this.isSelectingLocation = false,
    this.selectingFor,
    this.polylines,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentPosition; // Will be fetched instantly
  static const LatLng _fallbackPosition = LatLng(28.6139, 77.2090); // New Delhi fallback
  bool _isLoadingLocation = true;
  bool _hasLocationPermission = false;
  Set<Marker> _markers = {};
  LatLng? _selectedLocation; // Location being selected by user
  String? _selectedAddress; // Address of selected location
  bool _isLoadingAddress = false; // Loading state for address
  LatLng? _centerPosition; // Center position of map for draggable pin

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

    // Initialize selected location based on what we're selecting
    if (widget.isSelectingLocation) {
      if (widget.selectingFor == "pickup" && widget.pickupLocation != null) {
        _selectedLocation = widget.pickupLocation;
        _centerPosition = widget.pickupLocation;
        _getAddressFromLatLng(widget.pickupLocation!);
      } else if (widget.selectingFor == "drop" && widget.dropLocation != null) {
        _selectedLocation = widget.dropLocation;
        _centerPosition = widget.dropLocation;
        _getAddressFromLatLng(widget.dropLocation!);
      }
    }
  }

  @override
  void didUpdateWidget(MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update markers when pickup/drop locations change
    if (oldWidget.pickupLocation != widget.pickupLocation ||
        oldWidget.dropLocation != widget.dropLocation) {
      _updateLocationMarkers();
    }
  }

  // Update markers for pickup and drop locations
  void _updateLocationMarkers() {
    setState(() {
      _markers.clear();

      // Add current location marker
      if (_currentPosition != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: _currentPosition!,
            infoWindow: const InfoWindow(title: 'Your Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          ),
        );
      }

      // Add pickup location marker
      if (widget.pickupLocation != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('pickup_location'),
            position: widget.pickupLocation!,
            infoWindow: const InfoWindow(title: 'Pickup Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        );
      }

      // Add drop location marker
      if (widget.dropLocation != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('drop_location'),
            position: widget.dropLocation!,
            infoWindow: const InfoWindow(title: 'Drop Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );
      }
    });

    // Adjust camera to show all markers
    if (widget.pickupLocation != null || widget.dropLocation != null) {
      _fitMarkersInView();
    }
  }

  // Fit all markers in view
  void _fitMarkersInView() {
    if (_markers.isEmpty || _mapController == null) return;

    LatLngBounds bounds;
    List<LatLng> positions = _markers.map((m) => m.position).toList();

    if (positions.length == 1) {
      // Only one marker, just center on it
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: positions[0], zoom: 15.0),
        ),
      );
      return;
    }

    // Calculate bounds for all markers
    double? minLat, maxLat, minLng, maxLng;

    for (var pos in positions) {
      if (minLat == null || pos.latitude < minLat) minLat = pos.latitude;
      if (maxLat == null || pos.latitude > maxLat) maxLat = pos.latitude;
      if (minLng == null || pos.longitude < minLng) minLng = pos.longitude;
      if (maxLng == null || pos.longitude > maxLng) maxLng = pos.longitude;
    }

    bounds = LatLngBounds(
      southwest: LatLng(minLat!, minLng!),
      northeast: LatLng(maxLat!, maxLng!),
    );

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  // Get location instantly using last known position
  Future<void> _getInstantLocation() async {
    try {
      // Check permission
      var status = await Permission.location.status;
      if (!status.isGranted) {
        status = await Permission.location.request();
      }

      _hasLocationPermission = status.isGranted;

      if (status.isGranted) {
        // First, try to get last known position (instant - no GPS wait)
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
          // Add pickup/drop markers if provided
          _updateLocationMarkers();
        }

        // Then get precise location in background and update
        _getCurrentLocation();
      } else {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      // If error, try to get current location anyway
      _getCurrentLocation();
    }
  }

  // Get precise GPS location and update
  Future<void> _getCurrentLocation() async {
    try {
      // Get current precise position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      // Update all markers including pickup/drop
      _updateLocationMarkers();

      // Smoothly animate camera to precise location (only if no pickup/drop locations)
      if (widget.pickupLocation == null && widget.dropLocation == null) {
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
    if (!widget.isSelectingLocation) return;

    setState(() {
      _centerPosition = position.target;
    });
  }

  // Handle map camera idle (when dragging stops)
  void _onCameraIdle() async {
    if (!widget.isSelectingLocation || _centerPosition == null) return;

    setState(() {
      _selectedLocation = _centerPosition;
      _isLoadingAddress = true;
    });

    // Update marker for selected location
    _updateSelectionMarker(_centerPosition!);

    // Get address for the center position
    await _getAddressFromLatLng(_centerPosition!);

    setState(() {
      _isLoadingAddress = false;
    });
  }

  // Update marker for the location being selected
  void _updateSelectionMarker(LatLng position) {
    setState(() {
      // Remove old selection marker
      _markers.removeWhere((marker) =>
        marker.markerId.value == 'pickup_location' ||
        marker.markerId.value == 'drop_location');

      // Add new marker for selected location
      _markers.add(
        Marker(
          markerId: MarkerId(widget.selectingFor == "pickup" ? 'pickup_location' : 'drop_location'),
          position: position,
          infoWindow: InfoWindow(
            title: widget.selectingFor == "pickup" ? "Pickup Location" : "Drop Location",
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            widget.selectingFor == "pickup" ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
          ),
        ),
      );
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
        setState(() {
          _selectedAddress = '${place.street}, ${place.locality}';
        });
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
      setState(() {
        _selectedAddress = 'Selected location';
      });
    }
  }

  // Confirm selected location and return to previous screen
  void _confirmSelectedLocation() {
    if (_selectedLocation != null) {
      Navigator.pop(context, {
        'location': _selectedLocation,
        'address': _selectedAddress ?? 'Selected location',
        'isPickup': widget.selectingFor == "pickup",
      });
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialTarget = _selectedLocation ?? _currentPosition ?? _fallbackPosition;

    return Scaffold(
      appBar: widget.isSelectingLocation
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Select ${widget.selectingFor == "pickup" ? "Pickup" : "Drop"} Location',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            )
          : null,
      body: Stack(
        children: [
          // Map loads immediately with user's actual location
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: initialTarget,
              zoom: 15.0,
            ),
            style: _mapStyle,
            markers: _markers, // Show markers in all modes
            polylines: widget.polylines ?? {},
            myLocationEnabled: _hasLocationPermission,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
            compassEnabled: true,
            // Smooth animations
            rotateGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            zoomGesturesEnabled: true,
            // Better performance
            liteModeEnabled: false,
            mapToolbarEnabled: false,
            // Add camera movement handlers for draggable pin
            onCameraMove: widget.isSelectingLocation ? _onCameraMove : null,
            onCameraIdle: widget.isSelectingLocation ? _onCameraIdle : null,
          ),

          // Small loading indicator in top-right corner (non-blocking)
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

          // Location hint when permission is unavailable; map still remains usable.
          if (!_isLoadingLocation && !_hasLocationPermission)
            Positioned(
              top: widget.isSelectingLocation ? 16 : MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Location permission denied. Enable it for live location.',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Center pin for location selection (draggable)
          if (widget.isSelectingLocation)
            Center(
              child: Icon(
                widget.selectingFor == "pickup"
                    ? Icons.radio_button_checked
                    : Icons.location_on,
                color: widget.selectingFor == "pickup" ? Colors.green : Colors.red,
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

          // Zoom Controls (Right side - Uber/Rapido style)
          Positioned(
            right: 16,
            bottom: widget.isSelectingLocation ? 300 : 80,
            child: Column(
              children: [
                // Zoom In Button
                _buildMapControlButton(
                  icon: Icons.add,
                  onPressed: _zoomIn,
                ),
                const SizedBox(height: 8),
                // Zoom Out Button
                _buildMapControlButton(
                  icon: Icons.remove,
                  onPressed: _zoomOut,
                ),
              ],
            ),
          ),

          // Center Location Button (Bottom right)
          Positioned(
            right: 16,
            bottom: widget.isSelectingLocation ? 240 : 20,
            child: _buildMapControlButton(
              icon: Icons.my_location,
              onPressed: _centerOnCurrentLocation,
              color: const Color(0xFFFFC700),
            ),
          ),

          // Bottom sheet for location selection (like Rapido/Uber UI)
          if (widget.isSelectingLocation)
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
                              widget.selectingFor == "pickup"
                                  ? 'Set your pickup spot'
                                  : 'Set your destination',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            if (_selectedLocation != null)
                              TextButton(
                                onPressed: () {
                                  // Reset to current location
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
                                },
                                child: const Text(
                                  'Change',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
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

                        // Address field
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.selectingFor == "pickup"
                                    ? Icons.radio_button_checked
                                    : Icons.location_on,
                                color: widget.selectingFor == "pickup"
                                    ? Colors.green
                                    : Colors.red,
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
                                    : Text(
                                        _selectedAddress ?? 'Fetching location...',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.search, color: Colors.grey[600], size: 20),
                            ],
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
                              widget.selectingFor == "pickup"
                                  ? 'Confirm pickup'
                                  : widget.selectingFor == "drop"
                                      ? 'Search destination'
                                      : 'Confirm Location',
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
