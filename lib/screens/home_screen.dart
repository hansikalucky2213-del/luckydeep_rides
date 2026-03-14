import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'map_screen.dart';
import 'booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  LatLng? _pickupLocation;
  LatLng? _dropLocation;

  void updatePickupLocation(LatLng? location) {
    setState(() {
      _pickupLocation = location;
    });
  }

  void updateDropLocation(LatLng? location) {
    setState(() {
      _dropLocation = location;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final mapHeight = screenHeight * 0.5; // Half screen for map

    return Scaffold(
      body: Column(
        children: [
          // Map Screen - Top Half (50%)
          SizedBox(
            height: mapHeight,
            child: ClipRect(
              child: MapScreen(
                pickupLocation: _pickupLocation,
                dropLocation: _dropLocation,
              ),
            ),
          ),

          // Booking Screen - Bottom Half (50%)
          Expanded(
            child: BookingScreen(
              onPickupLocationSelected: updatePickupLocation,
              onDropLocationSelected: updateDropLocation,
            ),
          ),
        ],
      ),
    );
  }
}

