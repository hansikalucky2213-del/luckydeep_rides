import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:luckydeep_rides/screens/waiting_for_driver_screen.dart';

class VehicleSelectionScreen extends StatefulWidget {
  final LatLng pickupLocation;
  final LatLng dropLocation;
  final String pickupAddress;
  final String dropAddress;
  final String distance;
  final String duration;
  final double distanceInKm;
  final String? selectedService;

  const VehicleSelectionScreen({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.pickupAddress,
    required this.dropAddress,
    required this.distance,
    required this.duration,
    required this.distanceInKm,
    this.selectedService,
  });

  @override
  State<VehicleSelectionScreen> createState() => _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState extends State<VehicleSelectionScreen> {
  // Vehicle types with pricing
  final List<Map<String, dynamic>> _vehicleTypes = [
    {
      'name': 'LuckyDeep Mini',
      'type': 'Hatchback',
      'icon': '🚗',
      'capacity': '4 seats',
      'time': '2 mins',
      'basePrice': 50,
      'perKm': 8,
    },
    {
      'name': 'LuckyDeep Sedan',
      'type': 'Sedan',
      'icon': '🚘',
      'capacity': '4 seats',
      'time': '3 mins',
      'basePrice': 80,
      'perKm': 12,
    },
    {
      'name': 'LuckyDeep XL',
      'type': 'SUV',
      'icon': '🚙',
      'capacity': '6 seats',
      'time': '4 mins',
      'basePrice': 120,
      'perKm': 15,
    },
    {
      'name': 'LuckyDeep Auto',
      'type': 'Auto Rickshaw',
      'icon': '🛺',
      'capacity': '3 seats',
      'time': '2 mins',
      'basePrice': 30,
      'perKm': 6,
    },
  ];

  int _selectedVehicleIndex = 0;

  int _calculatePrice() {
    final vehicle = _vehicleTypes[_selectedVehicleIndex];
    final basePrice = vehicle['basePrice'] as int;
    final perKm = vehicle['perKm'] as int;
    return basePrice + (widget.distanceInKm * perKm).round();
  }

  void _bookRide() {
    final vehicle = _vehicleTypes[_selectedVehicleIndex];
    final price = _calculatePrice();

    // Navigate to waiting for driver screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WaitingForDriverScreen(
          pickupLocation: widget.pickupLocation,
          dropLocation: widget.dropLocation,
          pickupAddress: widget.pickupAddress,
          dropAddress: widget.dropAddress,
          vehicleName: vehicle['name'],
          distance: widget.distance,
          duration: widget.duration,
          price: price,
        ),
      ),
    );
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
        title: const Text(
          'Choose Vehicle',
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
          // Route info card
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.route, color: Colors.blue[700], size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.distance,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Estimated time: ${widget.duration}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Location summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildLocationRow(
                  Icons.radio_button_checked,
                  Colors.green,
                  widget.pickupAddress,
                ),
                const SizedBox(height: 8),
                _buildLocationRow(
                  Icons.location_on,
                  Colors.red,
                  widget.dropAddress,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const Divider(height: 1),

          // Vehicle selection list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _vehicleTypes.length,
              itemBuilder: (context, index) {
                final vehicle = _vehicleTypes[index];
                final isSelected = _selectedVehicleIndex == index;
                final basePrice = vehicle['basePrice'] as int;
                final perKm = vehicle['perKm'] as int;
                final price = basePrice + (widget.distanceInKm * perKm).round();

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedVehicleIndex = index;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.blue[50]
                          : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? Colors.blue
                            : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Vehicle icon
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              vehicle['icon'],
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Vehicle info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vehicle['name'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${vehicle['capacity']} • ${vehicle['time']} away',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Price
                        Text(
                          '₹$price',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Book button
          Container(
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _bookRide,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Book ${_vehicleTypes[_selectedVehicleIndex]['name']} • ₹${_calculatePrice()}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            address,
            style: const TextStyle(fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

