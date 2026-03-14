import 'package:flutter/material.dart';
import 'location_selection_screen.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'All Services',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose your ride',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    _buildServiceCard(
                      context,
                      '🚗',
                      'Ride',
                      hasPromo: true,
                      promoText: '25%',
                    ),
                    _buildServiceCard(
                      context,
                      '🏍️',
                      'Bike',
                      hasPromo: false,
                    ),
                    _buildServiceCard(
                      context,
                      '📅',
                      'Reserve',
                      hasPromo: false,
                      promoText: 'Promo',
                      isPromo: true,
                    ),
                    _buildServiceCard(
                      context,
                      '🛺',
                      'Auto',
                      hasPromo: false,
                    ),
                    _buildServiceCard(
                      context,
                      '🚙',
                      'Intercity',
                      hasPromo: true,
                      promoText: '25%',
                    ),
                    _buildServiceCard(
                      context,
                      '🚗',
                      'Rentals',
                      hasPromo: false,
                    ),
                    _buildServiceCard(
                      context,
                      '👔',
                      'Seniors',
                      hasPromo: false,
                    ),
                    _buildServiceCard(
                      context,
                      '📦',
                      'Courier',
                      hasPromo: true,
                      promoText: '25%',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context,
    String emoji,
    String title, {
    bool hasPromo = false,
    String promoText = '',
    bool isPromo = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Navigate to Location Selection Screen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LocationSelectionScreen(
                  selectedService: title, // Pass the selected service type
                ),
              ),
            );
          },
          child: Stack(
            children: [
              // Main content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              // Promo badge
              if (hasPromo || isPromo)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isPromo ? Colors.green[700] : Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasPromo)
                          const Icon(
                            Icons.local_offer,
                            size: 12,
                            color: Colors.white,
                          ),
                        if (hasPromo) const SizedBox(width: 4),
                        Text(
                          promoText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

