import 'package:flutter/material.dart';

class TripFilterScreen extends StatefulWidget {
  final DateTime? initialFromDate;
  final DateTime? initialToDate;

  const TripFilterScreen({
    super.key,
    this.initialFromDate,
    this.initialToDate,
  });

  @override
  State<TripFilterScreen> createState() => _TripFilterScreenState();
}

class _TripFilterScreenState extends State<TripFilterScreen> {
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _fromDate = widget.initialFromDate;
    _toDate = widget.initialToDate;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65, // 65% height (half screen)
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF2196F3),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter by Date',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Select date range to filter trips',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF1A1A1A)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // From Date
                  const Text(
                    'From Date',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _fromDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: Color(0xFF2196F3),
                                onPrimary: Colors.white,
                                onSurface: Color(0xFF1A1A1A),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (date != null) {
                        setState(() {
                          _fromDate = DateTime(date.year, date.month, date.day);
                          // If to date is before from date, clear it
                          if (_toDate != null && _toDate!.isBefore(_fromDate!)) {
                            _toDate = null;
                          }
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F9FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _fromDate != null
                              ? const Color(0xFF2196F3)
                              : const Color(0xFFE5F1FF),
                          width: _fromDate != null ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: _fromDate != null
                                ? const Color(0xFF2196F3)
                                : const Color(0xFF757575),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _fromDate != null
                                  ? _formatDate(_fromDate!)
                                  : 'Select start date',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: _fromDate != null
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: _fromDate != null
                                    ? const Color(0xFF1A1A1A)
                                    : const Color(0xFF757575),
                              ),
                            ),
                          ),
                          if (_fromDate != null)
                            IconButton(
                              icon: const Icon(
                                Icons.clear,
                                size: 20,
                                color: Color(0xFF757575),
                              ),
                              onPressed: () {
                                setState(() {
                                  _fromDate = null;
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // To Date
                  const Text(
                    'To Date',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _toDate ?? DateTime.now(),
                        firstDate: _fromDate ?? DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: Color(0xFF2196F3),
                                onPrimary: Colors.white,
                                onSurface: Color(0xFF1A1A1A),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (date != null) {
                        setState(() {
                          _toDate = DateTime(date.year, date.month, date.day);
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F9FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _toDate != null
                              ? const Color(0xFF2196F3)
                              : const Color(0xFFE5F1FF),
                          width: _toDate != null ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: _toDate != null
                                ? const Color(0xFF2196F3)
                                : const Color(0xFF757575),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _toDate != null
                                  ? _formatDate(_toDate!)
                                  : 'Select end date',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight:
                                    _toDate != null ? FontWeight.w600 : FontWeight.w500,
                                color: _toDate != null
                                    ? const Color(0xFF1A1A1A)
                                    : const Color(0xFF757575),
                              ),
                            ),
                          ),
                          if (_toDate != null)
                            IconButton(
                              icon: const Icon(
                                Icons.clear,
                                size: 20,
                                color: Color(0xFF757575),
                              ),
                              onPressed: () {
                                setState(() {
                                  _toDate = null;
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Quick filters
                  const Text(
                    'Quick Filters',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildQuickFilterChip('Today', () {
                        final now = DateTime.now();
                        setState(() {
                          _fromDate = DateTime(now.year, now.month, now.day);
                          _toDate = DateTime(now.year, now.month, now.day);
                        });
                      }),
                      _buildQuickFilterChip('Yesterday', () {
                        final yesterday =
                            DateTime.now().subtract(const Duration(days: 1));
                        setState(() {
                          _fromDate =
                              DateTime(yesterday.year, yesterday.month, yesterday.day);
                          _toDate = DateTime(yesterday.year, yesterday.month, yesterday.day);
                        });
                      }),
                      _buildQuickFilterChip('Last 7 Days', () {
                        final now = DateTime.now();
                        final sevenDaysAgo = now.subtract(const Duration(days: 7));
                        setState(() {
                          _fromDate = DateTime(
                              sevenDaysAgo.year, sevenDaysAgo.month, sevenDaysAgo.day);
                          _toDate = DateTime(now.year, now.month, now.day);
                        });
                      }),
                      _buildQuickFilterChip('Last 30 Days', () {
                        final now = DateTime.now();
                        final thirtyDaysAgo = now.subtract(const Duration(days: 30));
                        setState(() {
                          _fromDate = DateTime(
                              thirtyDaysAgo.year, thirtyDaysAgo.month, thirtyDaysAgo.day);
                          _toDate = DateTime(now.year, now.month, now.day);
                        });
                      }),
                      _buildQuickFilterChip('This Month', () {
                        final now = DateTime.now();
                        setState(() {
                          _fromDate = DateTime(now.year, now.month, 1);
                          _toDate = DateTime(now.year, now.month, now.day);
                        });
                      }),
                      _buildQuickFilterChip('Last Month', () {
                        final now = DateTime.now();
                        final lastMonth = DateTime(now.year, now.month - 1, 1);
                        final lastDay = DateTime(now.year, now.month, 0);
                        setState(() {
                          _fromDate = lastMonth;
                          _toDate = lastDay;
                        });
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Action buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'cleared': true,
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Clear Filter',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'fromDate': _fromDate,
                          'toDate': _toDate,
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Apply Filter',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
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

  // Quick filter chip builder
  Widget _buildQuickFilterChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F9FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5F1FF)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2196F3),
          ),
        ),
      ),
    );
  }

  // Format date helper
  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}

