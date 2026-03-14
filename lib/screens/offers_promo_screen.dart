import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OffersPromoScreen extends StatefulWidget {
  final Function(String promoCode, int discount)? onPromoApplied;

  const OffersPromoScreen({super.key, this.onPromoApplied});

  @override
  State<OffersPromoScreen> createState() => _OffersPromoScreenState();
}

class _OffersPromoScreenState extends State<OffersPromoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _promoController = TextEditingController();

  final List<Map<String, dynamic>> _activeOffers = [
    {
      'code': 'FIRST50',
      'title': 'First Ride Offer',
      'description': 'Get 50% off on your first ride',
      'discount': 50,
      'discountType': 'percentage',
      'maxDiscount': 100,
      'minAmount': 0,
      'validTill': 'Valid till Feb 28, 2026',
      'termsCount': 3,
      'color': Colors.blue,
    },
    {
      'code': 'SAVE100',
      'title': 'Flat ₹100 Off',
      'description': 'Save ₹100 on rides above ₹500',
      'discount': 100,
      'discountType': 'flat',
      'minAmount': 500,
      'validTill': 'Valid till Feb 15, 2026',
      'termsCount': 2,
      'color': Colors.green,
    },
    {
      'code': 'WEEKEND25',
      'title': 'Weekend Special',
      'description': 'Get 25% off on weekend rides',
      'discount': 25,
      'discountType': 'percentage',
      'maxDiscount': 150,
      'minAmount': 200,
      'validTill': 'Valid only on Sat & Sun',
      'termsCount': 4,
      'color': Colors.orange,
    },
  ];

  final List<Map<String, dynamic>> _bankOffers = [
    {
      'code': 'HDFC10',
      'title': 'HDFC Bank Offer',
      'description': '10% cashback with HDFC cards',
      'discount': 10,
      'discountType': 'percentage',
      'maxDiscount': 200,
      'minAmount': 300,
      'validTill': 'Valid till Mar 31, 2026',
      'termsCount': 5,
      'color': Colors.indigo,
      'bankLogo': Icons.account_balance,
    },
    {
      'code': 'SBI20',
      'title': 'SBI Card Offer',
      'description': 'Flat ₹20 off with SBI cards',
      'discount': 20,
      'discountType': 'flat',
      'minAmount': 150,
      'validTill': 'Valid till Feb 28, 2026',
      'termsCount': 3,
      'color': Colors.blue,
      'bankLogo': Icons.account_balance,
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
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromoCode(String code, int discount) {
    if (widget.onPromoApplied != null) {
      widget.onPromoApplied!(code, discount);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Promo code "$code" applied successfully!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Offers & Promos',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              // Promo Code Input
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promoController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: 'Enter promo code',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[400],
                          ),
                          prefixIcon: const Icon(
                            Icons.local_offer,
                            color: Color(0xFF757575),
                            size: 22,
                          ),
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
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (_promoController.text.isNotEmpty) {
                          _applyPromoCode(_promoController.text, 50);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Apply',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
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
                  Tab(text: 'Available Offers'),
                  Tab(text: 'Bank Offers'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOffersList(_activeOffers),
          _buildOffersList(_bankOffers),
        ],
      ),
    );
  }

  Widget _buildOffersList(List<Map<String, dynamic>> offers) {
    if (offers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No offers available',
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
      itemCount: offers.length,
      itemBuilder: (context, index) {
        final offer = offers[index];
        return _buildOfferCard(offer);
      },
    );
  }

  Widget _buildOfferCard(Map<String, dynamic> offer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (offer['color'] as Color).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (offer['color'] as Color).withOpacity(0.1),
                  (offer['color'] as Color).withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: offer['color'],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    offer.containsKey('bankLogo')
                        ? offer['bankLogo']
                        : Icons.local_offer,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer['title'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        offer['description'],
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

          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Promo Code
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F9FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFE5F1FF),
                      style: BorderStyle.solid,
                      strokeAlign: BorderSide.strokeAlignInside,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          offer['code'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2196F3),
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: offer['code']),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Code copied to clipboard'),
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2196F3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.copy,
                                color: Colors.white,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'COPY',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Offer Details
                Row(
                  children: [
                    Expanded(
                      child: _buildOfferDetail(
                        Icons.discount,
                        offer['discountType'] == 'percentage'
                            ? '${offer['discount']}% OFF'
                            : '₹${offer['discount']} OFF',
                      ),
                    ),
                    if (offer['minAmount'] > 0) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildOfferDetail(
                          Icons.shopping_cart,
                          'Min ₹${offer['minAmount']}',
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 12),

                // Valid Till & T&C
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      offer['validTill'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _showTermsDialog(offer),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'T&C Apply',
                        style: TextStyle(
                          fontSize: 12,
                          color: offer['color'],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Apply Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _applyPromoCode(
                      offer['code'],
                      offer['discount'],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: offer['color'],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Apply Offer',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferDetail(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF757575)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(Map<String, dynamic> offer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Terms & Conditions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Valid for ${offer['title'].toLowerCase()}'),
            const SizedBox(height: 8),
            if (offer['minAmount'] > 0)
              Text('• Minimum order value: ₹${offer['minAmount']}'),
            const SizedBox(height: 8),
            if (offer.containsKey('maxDiscount'))
              Text('• Maximum discount: ₹${offer['maxDiscount']}'),
            const SizedBox(height: 8),
            Text('• ${offer['validTill']}'),
            const SizedBox(height: 8),
            const Text('• Cannot be combined with other offers'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

