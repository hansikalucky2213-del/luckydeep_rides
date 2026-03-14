import 'package:flutter/material.dart';
import 'trip_details_screen.dart';
import 'trip_filter_screen.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  // Date range filter state
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isDateFilterActive = false;

  // Sample trip data
  final List<Map<String, dynamic>> _allTrips = [
    {
      'id': '1',
      'date': 'Today, 2:30 PM',
      'pickupAddress': '12, Palm Avenue, Greenwood Estate',
      'dropAddress': 'Tech Plaza, Sector 45, Cyber City',
      'distance': '4.2 km',
      'duration': '15 mins',
      'fare': 120,
      'vehicleType': 'Mini Sedan',
      'status': 'Completed',
      'driverName': 'Rajesh Kumar',
      'vehicleNumber': 'DL 01 AB 1234',
    },
    {
      'id': '2',
      'date': 'Yesterday, 9:15 AM',
      'pickupAddress': 'Home - Greenwood Estate',
      'dropAddress': 'Office - Cyber Park',
      'distance': '8.5 km',
      'duration': '25 mins',
      'fare': 180,
      'vehicleType': 'Auto',
      'status': 'Completed',
      'driverName': 'Amit Singh',
      'vehicleNumber': 'DL 02 CD 5678',
    },
    {
      'id': '3',
      'date': 'Jan 30, 6:45 PM',
      'pickupAddress': 'Mall Road Shopping Center',
      'dropAddress': '12, Palm Avenue, Greenwood',
      'distance': '3.8 km',
      'duration': '12 mins',
      'fare': 95,
      'vehicleType': 'Bike',
      'status': 'Completed',
      'driverName': 'Vikram',
      'vehicleNumber': 'DL 03 EF 9012',
    },
    {
      'id': '4',
      'date': 'Jan 29, 11:20 AM',
      'pickupAddress': 'Railway Station, Platform 3',
      'dropAddress': 'Hotel Taj, Main Road',
      'distance': '12.4 km',
      'duration': '35 mins',
      'fare': 280,
      'vehicleType': 'Sedan',
      'status': 'Completed',
      'driverName': 'Suresh Kumar',
      'vehicleNumber': 'DL 04 GH 3456',
    },
    {
      'id': '5',
      'date': 'Jan 28, 4:00 PM',
      'pickupAddress': 'Airport Terminal 3',
      'dropAddress': 'Home - Greenwood Estate',
      'distance': '18.2 km',
      'duration': '45 mins',
      'fare': 420,
      'vehicleType': 'SUV',
      'status': 'Completed',
      'driverName': 'Ramesh',
      'vehicleNumber': 'DL 05 IJ 7890',
    },
  ];

  final List<Map<String, dynamic>> _cancelledTrips = [
    {
      'id': '6',
      'date': 'Jan 27, 10:00 AM',
      'pickupAddress': 'Home - Greenwood Estate',
      'dropAddress': 'City Center Mall',
      'reason': 'Cancelled by you',
      'status': 'Cancelled',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back button
        title: const Text(
          'Trip History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        actions: [
          // Calendar/Date Filter Button
          IconButton(
            icon: Stack(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF2196F3),
                  size: 26,
                ),
                if (_isDateFilterActive)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showDateFilterSheet,
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search trips by location',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF757575),
                      size: 22,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF5F9FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5F1FF)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5F1FF)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF2196F3),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
              ),

              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF2196F3),
                unselectedLabelColor: const Color(0xFF757575),
                labelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                indicatorColor: const Color(0xFF2196F3),
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: 'Completed'),
                  Tab(text: 'Cancelled'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTripList(_allTrips, isCompleted: true),
          _buildTripList(_cancelledTrips, isCompleted: false),
        ],
      ),
    );
  }

  Widget _buildTripList(List<Map<String, dynamic>> trips, {required bool isCompleted}) {
    if (trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              isCompleted ? 'No completed trips yet' : 'No cancelled trips',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];
        return _buildTripCard(trip, isCompleted);
      },
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (isCompleted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TripDetailsScreen(trip: trip),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date & Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      trip['date'],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF757575),
                      ),
                    ),
                    if (isCompleted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Completed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4CAF50),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Cancelled',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Locations
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 30,
                          color: Colors.grey[300],
                          margin: const EdgeInsets.symmetric(vertical: 4),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF5252),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip['pickupAddress'],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            trip['dropAddress'],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Trip Info
                if (isCompleted) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F9FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _buildTripInfo(
                          Icons.directions_car,
                          trip['vehicleType'],
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          color: const Color(0xFFE5F1FF),
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        _buildTripInfo(
                          Icons.navigation,
                          trip['distance'],
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          color: const Color(0xFFE5F1FF),
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        _buildTripInfo(
                          Icons.schedule,
                          trip['duration'],
                        ),
                        const Spacer(),
                        Text(
                          '₹${trip['fare']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Re-book Button
                  OutlinedButton.icon(
                    onPressed: () {
                      // Implement re-book functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Re-booking trip...'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Re-book'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2196F3),
                      side: const BorderSide(color: Color(0xFFE5F1FF)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ] else ...[
                  Text(
                    trip['reason'],
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF757575),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF757575),
          ),
        ),
      ],
    );
  }

  // Show date filter screen as bottom sheet (half screen)
  void _showDateFilterSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TripFilterScreen(
        initialFromDate: _fromDate,
        initialToDate: _toDate,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (result['cleared'] == true) {
          _fromDate = null;
          _toDate = null;
          _isDateFilterActive = false;
        } else {
          _fromDate = result['fromDate'];
          _toDate = result['toDate'];
          _isDateFilterActive = _fromDate != null || _toDate != null;
        }
      });

      // Show feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isDateFilterActive
              ? 'Date filter applied'
              : 'Filter cleared'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

