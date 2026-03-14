import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:luckydeep_rides/screens/waiting_for_driver_screen.dart';
import 'package:luckydeep_rides/screens/offers_promo_screen.dart';

class RoutePreviewScreen extends StatefulWidget {
  final LatLng pickupLocation;
  final LatLng dropLocation;
  final String pickupAddress;
  final String dropAddress;
  final String? selectedService;

  const RoutePreviewScreen({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.pickupAddress,
    required this.dropAddress,
    this.selectedService,
  });

  @override
  State<RoutePreviewScreen> createState() => _RoutePreviewScreenState();
}

class _RoutePreviewScreenState extends State<RoutePreviewScreen> {
  static const String _googleApiKey = 'AIzaSyATuKJy1XaJXIXYZShE8lgt_iVuxH3Dh6Q';

  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  String _distance = '';
  String _duration = '';
  bool _isLoadingRoute = true;
  double _distanceInKm = 0;

  // Promo/Offer state
  String? _appliedPromoCode;
  int _promoDiscount = 0;

  // Uber/Rapido style map styling
  static const String _mapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#f5f5f5"}]
    },
    {
      "elementType": "labels.icon",
      "stylers": [{"visibility": "off"}]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#616161"}]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [{"color": "#f5f5f5"}]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [{"color": "#eeeeee"}]
    },
    {
      "featureType": "poi.park",
      "elementType": "geometry",
      "stylers": [{"color": "#e5e5e5"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [{"color": "#ffffff"}]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [{"color": "#dadada"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#c9c9c9"}]
    }
  ]
  ''';

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    // Set markers
    _setMarkers();

    // Get route using Directions API
    await _getDirections();
  }

  void _setMarkers() {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('pickup'),
          position: widget.pickupLocation,
          infoWindow: InfoWindow(title: 'Pickup', snippet: widget.pickupAddress),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
        Marker(
          markerId: const MarkerId('drop'),
          position: widget.dropLocation,
          infoWindow: InfoWindow(title: 'Drop', snippet: widget.dropAddress),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      };
    });
  }

  Future<void> _getDirections() async {
    try {
      final origin = '${widget.pickupLocation.latitude},${widget.pickupLocation.longitude}';
      final destination = '${widget.dropLocation.latitude},${widget.dropLocation.longitude}';

      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=$origin'
        '&destination=$destination'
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

          // Extract distance and duration
          setState(() {
            _distance = leg['distance']['text'];
            _duration = leg['duration']['text'];
            _distanceInKm = (leg['distance']['value'] / 1000).toDouble();
          });

          // Decode polyline points
          final polylinePoints = route['overview_polyline']['points'];
          final points = _decodePolyline(polylinePoints);

          // Create blue polyline (Uber/Rapido style)
          setState(() {
            _polylines = {
              Polyline(
                polylineId: const PolylineId('route'),
                points: points,
                color: const Color(0xFF4285F4), // Google blue / Uber blue
                width: 5,
                patterns: [], // Solid line
                startCap: Cap.roundCap,
                endCap: Cap.roundCap,
                jointType: JointType.round,
              ),
            };
            _isLoadingRoute = false;
          });

          // Fit map to show entire route
          _fitRouteBounds();
        } else {
          _showError('Failed to get route: ${data['status']}');
        }
      } else {
        _showError('Failed to connect to Google Maps API');
      }
    } catch (e) {
      _showError('Error getting directions: $e');
    }
  }

  // Decode polyline from Google Directions API
  List<LatLng> _decodePolyline(String encoded) {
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

  Future<void> _fitRouteBounds() async {
    if (_mapController == null) {
      print('Map controller is null');
      return;
    }

    try {
      print('=== FIT ROUTE BOUNDS CALLED ===');

      // Create bounds for pickup and drop locations
      double minLat = widget.pickupLocation.latitude < widget.dropLocation.latitude
          ? widget.pickupLocation.latitude
          : widget.dropLocation.latitude;
      double maxLat = widget.pickupLocation.latitude > widget.dropLocation.latitude
          ? widget.pickupLocation.latitude
          : widget.dropLocation.latitude;
      double minLng = widget.pickupLocation.longitude < widget.dropLocation.longitude
          ? widget.pickupLocation.longitude
          : widget.dropLocation.longitude;
      double maxLng = widget.pickupLocation.longitude > widget.dropLocation.longitude
          ? widget.pickupLocation.longitude
          : widget.dropLocation.longitude;

      // Calculate center point - map is fixed at 50%
      final centerLat = (minLat + maxLat) / 2;
      final centerLng = (minLng + maxLng) / 2;

      // Small shift since map is fixed at 50%
      final latRange = maxLat - minLat;
      final shiftAmount = latRange * 0.15;

      // Calculate appropriate zoom level
      final latDiff = maxLat - minLat;
      final lngDiff = maxLng - minLng;
      final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;

      // Adjust zoom based on distance
      double zoom = 14.0;
      if (maxDiff < 0.01) {
        zoom = 15.0;
      } else if (maxDiff < 0.05) {
        zoom = 13.5;
      } else if (maxDiff < 0.1) {
        zoom = 12.5;
      } else {
        zoom = 11.5;
      }

      print('Moving to: center=(${centerLat + shiftAmount}, $centerLng), zoom=$zoom');

      // Apply camera update with shifted center - AWAIT the animation
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(centerLat + shiftAmount, centerLng),
            zoom: zoom,
            tilt: 0,
            bearing: 0,
          ),
        ),
      );

      print('Route bounds fitted successfully');
    } catch (e) {
      print('Error fitting bounds: $e');
      // Fallback to simple bounds
      try {
        double minLat = widget.pickupLocation.latitude < widget.dropLocation.latitude
            ? widget.pickupLocation.latitude
            : widget.dropLocation.latitude;
        double maxLat = widget.pickupLocation.latitude > widget.dropLocation.latitude
            ? widget.pickupLocation.latitude
            : widget.dropLocation.latitude;
        double minLng = widget.pickupLocation.longitude < widget.dropLocation.longitude
            ? widget.pickupLocation.longitude
            : widget.dropLocation.longitude;
        double maxLng = widget.pickupLocation.longitude > widget.dropLocation.longitude
            ? widget.pickupLocation.longitude
            : widget.dropLocation.longitude;

        final centerLat = (minLat + maxLat) / 2;
        final centerLng = (minLng + maxLng) / 2;

        await _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(centerLat, centerLng),
              zoom: 13,
            ),
          ),
        );
      } catch (e2) {
        print('Fallback also failed: $e2');
      }
    }
  }

  Future<void> _centerOnLocations() async {
    if (_mapController == null) {
      print('Map controller is null for center on locations');
      return;
    }

    try {
      print('=== CENTER ON PICKUP LOCATION CALLED ===');

      // Calculate the offset needed to center pickup in visible map area (top 50%)
      // Small offset since map is fixed at 50%
      final offsetInDegrees = 0.0015;

      print('Moving to pickup: ${widget.pickupLocation.latitude + offsetInDegrees}, ${widget.pickupLocation.longitude}');

      // AWAIT the animation to complete
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              widget.pickupLocation.latitude + offsetInDegrees,
              widget.pickupLocation.longitude,
            ),
            zoom: 16.0,
            tilt: 0,
            bearing: 0,
          ),
        ),
      );

      print('Centered on pickup location successfully');
    } catch (e) {
      print('Error centering on location: $e');
    }
  }

  void _showError(String message) {
    setState(() {
      _isLoadingRoute = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final appBarHeight = AppBar().preferredSize.height + MediaQuery.of(context).padding.top;
    final availableHeight = screenHeight - appBarHeight;
    final mapHeight = availableHeight * 0.5; // Map is ALWAYS 50% of available height

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Confirm Ride',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Map section - FIXED at 50%
          SizedBox(
            height: mapHeight,
            child: Stack(
              children: [
                // Map
                GoogleMap(
                  onMapCreated: (controller) {
                    _mapController = controller;
                    Future.delayed(const Duration(milliseconds: 500), () {
                      _fitRouteBounds();
                    });
                  },
                  initialCameraPosition: CameraPosition(
                    target: widget.pickupLocation,
                    zoom: 14,
                  ),
                  style: _mapStyle,
                  markers: _markers,
                  polylines: _polylines,
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: false,
                ),

                // Loading overlay
                if (_isLoadingRoute)
                  Container(
                    color: Colors.white.withValues(alpha: 0.8),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.blue),
                          SizedBox(height: 16),
                          Text(
                            'Finding best route...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Route info card on top of map
                if (!_isLoadingRoute)
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.route, color: Colors.blue[700], size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _distance,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Estimated time: $_duration',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Map control buttons (always in map section)
                if (!_isLoadingRoute)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Column(
                      children: [
                        // Zoom out button (show full route)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _fitRouteBounds();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 48,
                                height: 48,
                                padding: const EdgeInsets.all(12),
                                child: Icon(
                                  Icons.zoom_out_map,
                                  color: Colors.grey[800],
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Location button (center on locations)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _centerOnLocations();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 48,
                                height: 48,
                                padding: const EdgeInsets.all(12),
                                child: Icon(
                                  Icons.my_location,
                                  color: Colors.blue[700],
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Vehicle Selection Section - FIXED at 50% (bottom half)
          Expanded(
            child: VehicleSelectionWidget(
              pickupLocation: widget.pickupLocation,
              dropLocation: widget.dropLocation,
              pickupAddress: widget.pickupAddress,
              dropAddress: widget.dropAddress,
              distance: _distance,
              duration: _duration,
              distanceInKm: _distanceInKm,
              selectedService: widget.selectedService,
              appliedPromoCode: _appliedPromoCode,
              promoDiscount: _promoDiscount,
              onPromoTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OffersPromoScreen(
                      onPromoApplied: (code, discount) {
                        setState(() {
                          _appliedPromoCode = code;
                          _promoDiscount = discount;
                        });
                      },
                    ),
                  ),
                );
              },
              onPromoRemove: () {
                setState(() {
                  _appliedPromoCode = null;
                  _promoDiscount = 0;
                });
              },
            ),
          ),
        ],
      ),
    );
  }


  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}


// ===== VEHICLE SELECTION WIDGET (Embedded, No Scaffold) =====
// Premium UI Design - Rapido/Uber Style
class VehicleSelectionWidget extends StatefulWidget {
  final LatLng pickupLocation;
  final LatLng dropLocation;
  final String pickupAddress;
  final String dropAddress;
  final String distance;
  final String duration;
  final double distanceInKm;
  final String? selectedService;
  final String? appliedPromoCode;
  final int promoDiscount;
  final VoidCallback onPromoTap;
  final VoidCallback onPromoRemove;

  const VehicleSelectionWidget({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.pickupAddress,
    required this.dropAddress,
    required this.distance,
    required this.duration,
    required this.distanceInKm,
    this.selectedService,
    this.appliedPromoCode,
    required this.promoDiscount,
    required this.onPromoTap,
    required this.onPromoRemove,
  });

  @override
  State<VehicleSelectionWidget> createState() => _VehicleSelectionWidgetState();
}

class _VehicleSelectionWidgetState extends State<VehicleSelectionWidget> {
  final List<Map<String, dynamic>> _vehicleTypes = [
    {
      'name': 'Bike Saver',
      'type': 'Bike',
      'icon': '🏍️',
      'capacity': '1',
      'time': '3 min',
      'basePrice': 20,
      'perKm': 4,
      'serviceType': 'Bike',
      'badge': 'POPULAR',
      'discount': '50% off',
    },
    {
      'name': 'Auto',
      'type': 'Auto Rickshaw',
      'icon': '🛺',
      'capacity': '3',
      'time': '1 min',
      'basePrice': 30,
      'perKm': 6,
      'serviceType': 'Auto',
      'badge': 'FASTEST',
      'discount': null,
    },
    {
      'name': 'Bike',
      'type': 'Bike',
      'icon': '🏍️',
      'capacity': '1',
      'time': '3 min',
      'basePrice': 50,
      'perKm': 8,
      'serviceType': 'Ride',
      'badge': null,
      'discount': null,
    },
    {
      'name': 'Premier',
      'type': 'Sedan',
      'icon': '🚘',
      'capacity': '4',
      'time': '5 min',
      'basePrice': 80,
      'perKm': 12,
      'serviceType': 'Ride',
      'badge': 'COMFORT',
      'discount': null,
    },
  ];

  int _selectedVehicleIndex = 0;

  @override
  void initState() {
    super.initState();
    _autoSelectVehicle();
  }

  void _autoSelectVehicle() {
    if (widget.selectedService != null) {
      final index = _vehicleTypes.indexWhere((v) => v['serviceType'] == widget.selectedService);
      if (index != -1) setState(() => _selectedVehicleIndex = index);
    }
  }

  int _calculatePrice() {
    final vehicle = _vehicleTypes[_selectedVehicleIndex];
    int price = vehicle['basePrice'] + (widget.distanceInKm * vehicle['perKm']).round();
    if (widget.appliedPromoCode != null) price = (price - widget.promoDiscount).clamp(0, price);
    return price;
  }

  void _bookRide() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WaitingForDriverScreen(
          pickupLocation: widget.pickupLocation,
          dropLocation: widget.dropLocation,
          pickupAddress: widget.pickupAddress,
          dropAddress: widget.dropAddress,
          vehicleName: _vehicleTypes[_selectedVehicleIndex]['name'],
          distance: widget.distance,
          duration: widget.duration,
          price: _calculatePrice(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: Column(
        children: [
          // Header - "Choose a ride"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              'Choose a ride',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.grey[900],
                letterSpacing: -0.3,
              ),
            ),
          ),

          // Vehicle list with premium design
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: _vehicleTypes.length,
              itemBuilder: (context, index) {
                final vehicle = _vehicleTypes[index];
                final isSelected = _selectedVehicleIndex == index;
                final basePrice = vehicle['basePrice'] as int;
                final perKm = vehicle['perKm'] as int;
                final price = basePrice + (widget.distanceInKm * perKm).round();
                final originalPrice = vehicle['discount'] != null ? (price * 1.5).round() : null;

                return GestureDetector(
                  onTap: () => setState(() => _selectedVehicleIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF2196F3) : Colors.grey[200]!,
                        width: isSelected ? 2.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFF2196F3).withValues(alpha: 0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Vehicle icon with badge
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFE3F2FD) : Colors.grey[100],
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  vehicle['icon'],
                                  style: const TextStyle(fontSize: 32),
                                ),
                              ),
                            ),
                            // Badge (Popular, Fastest, etc.)
                            if (vehicle['badge'] != null)
                              Positioned(
                                top: -6,
                                right: -6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: vehicle['badge'] == 'FASTEST'
                                        ? const Color(0xFF4CAF50)
                                        : const Color(0xFFFF9800),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (vehicle['badge'] == 'FASTEST')
                                        const Icon(Icons.bolt, color: Colors.white, size: 10),
                                      const SizedBox(width: 2),
                                      Text(
                                        vehicle['badge'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 8,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),

                        // Vehicle details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    vehicle['name'],
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey[900],
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.person, size: 11, color: Colors.grey[700]),
                                        const SizedBox(width: 2),
                                        Text(
                                          vehicle['capacity'],
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${vehicle['time']}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              if (vehicle['discount'] != null) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    vehicle['discount'],
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Price
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (originalPrice != null) ...[
                              Text(
                                '₹$originalPrice',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[500],
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(height: 2),
                            ],
                            Text(
                              '₹$price',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.grey[900],
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom section (Payment + Book button)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Payment method (if promo applied, show it here)
                  if (widget.appliedPromoCode != null)
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_offer, color: Color(0xFF2E7D32), size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.appliedPromoCode!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                Text(
                                  'You saved ₹${widget.promoDiscount}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: Colors.grey[600], size: 18),
                            onPressed: widget.onPromoRemove,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),

                  // Payment selector
                  InkWell(
                    onTap: widget.onPromoTap,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4CAF50),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.appliedPromoCode == null ? 'Apply Coupon' : 'Cash',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[900],
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[600]),
                        ],
                      ),
                    ),
                  ),

                  // Book button - Rapido/Uber style
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _bookRide,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A1A1A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Choose ${_vehicleTypes[_selectedVehicleIndex]['name']}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

