import 'package:flutter/material.dart';

class RideHistoryScreen extends StatelessWidget {
  const RideHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ride History', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Your past rides', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
                      IconButton(icon: const Icon(Icons.search), onPressed: () {}),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 8,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildRideCard(context, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideCard(BuildContext context, int index) {
    final rides = [
      {'type': 'Mini', 'from': 'Connaught Place', 'to': 'Cyber City', 'date': 'Dec 7, 2025', 'fare': '₹185'},
      {'type': 'Sedan', 'from': 'Airport Terminal 3', 'to': 'Nehru Place', 'date': 'Dec 6, 2025', 'fare': '₹320'},
      {'type': 'Auto', 'from': 'Saket', 'to': 'Hauz Khas', 'date': 'Dec 5, 2025', 'fare': '₹85'},
      {'type': 'SUV', 'from': 'Dwarka', 'to': 'Gurgaon', 'date': 'Dec 4, 2025', 'fare': '₹450'},
      {'type': 'Mini', 'from': 'Rohini', 'to': 'Karol Bagh', 'date': 'Dec 3, 2025', 'fare': '₹150'},
      {'type': 'Sedan', 'from': 'Vasant Kunj', 'to': 'IGI Airport', 'date': 'Dec 2, 2025', 'fare': '₹280'},
      {'type': 'Mini', 'from': 'Lajpat Nagar', 'to': 'Greater Kailash', 'date': 'Dec 1, 2025', 'fare': '₹120'},
      {'type': 'Auto', 'from': 'Karol Bagh', 'to': 'Rajendra Place', 'date': 'Nov 30, 2025', 'fare': '₹60'},
    ];

    final ride = rides[index];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                  child: Icon(Icons.directions_car, color: Colors.blue[700], size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ride['type']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('${ride['from']} → ${ride['to']}', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                      const SizedBox(height: 2),
                      Text(ride['date']!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
                Text(ride['fare']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


