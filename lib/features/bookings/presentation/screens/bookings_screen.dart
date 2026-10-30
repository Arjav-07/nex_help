import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  // Theme tokens matching service_detail_screen.dart exactly
  static const Color _kBrandBlue = Color(0xFF0256F7);
  static const Color _kTextDark = Color(0xFF111827);
  static const Color _kTextMuted = Color(0xFF6B7280);
  static const Color _kBorderLight = Color(0xFFE5E7EB);
  static const Color _kBadgeBg = Color(0xFFEEF2FF);
  static const Color _kBgColor = Color(0xFFF5F2EC);

  String _selectedTab = 'Active (1)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopAppBar(),

            // Content List
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  // Tabs Row
                  Row(
                    children: [
                      _buildTab('Active (1)'),
                      const SizedBox(width: 8),
                      _buildTab('Completed (3)'),
                      const SizedBox(width: 8),
                      _buildTab('Cancelled (0)'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_selectedTab == 'Active (1)') ...[
                    // Active Ongoing Booking Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(
                                      Icons.two_wheeler_rounded,
                                      size: 14,
                                      color: Color(0xFF047857),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'PRO ON THE WAY • ~11:05 AM',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF047857),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Text(
                                '#HM-2024-8841',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _kTextMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.network(
                                      'https://images.unsplash.com/photo-1544717305-2782549b5136?w=200&auto=format&fit=crop',
                                      width: 54,
                                      height: 54,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 13,
                                      height: 13,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'Wiring Work & Short Circuit',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: _kTextDark,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Assigned: Rajesh Kumar (Voltaic Electric)',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: _kBrandBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFF1F5F9)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.location_on, size: 14, color: _kBrandBlue),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Flat 402, Shivalik Heights, VIP Road, Surat',
                                    style: TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 11.5,
                                      color: _kTextMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    context.push(Routes.chatDetail);
                                  },
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _kBrandBlue,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Live Chat',
                                          style: TextStyle(
                                            fontFamily: 'SFPro',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Rajesh is 2.4 km away on VIP Road.'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: _kBorderLight, width: 1),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(
                                          Icons.navigation_outlined,
                                          size: 15,
                                          color: _kTextDark,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Track Pro (2.4 km)',
                                          style: TextStyle(
                                            fontFamily: 'SFPro',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: _kTextDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Past Bookings
                    _buildCompletedCard(
                      title: 'Deep Bathroom Cleaning',
                      provider: 'CleanPro Services Surat',
                      date: 'Yesterday, 3:30 PM',
                      price: '₹399',
                      status: 'Completed',
                    ),
                    const SizedBox(height: 12),
                    _buildCompletedCard(
                      title: 'Waterproof Wall Primer',
                      provider: 'Amit Patel (Painter Pro)',
                      date: '16 Sep 2024, 11:00 AM',
                      price: '₹999',
                      status: 'Completed',
                    ),
                    const SizedBox(height: 12),
                    _buildCompletedCard(
                      title: 'Water Motor Pump Overhaul',
                      provider: 'Kailash Water Motor',
                      date: '12 Sep 2024, 4:15 PM',
                      price: '₹349',
                      status: 'Completed',
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: _kBgColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'My Bookings',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 1.5),
              Text(
                'Track ongoing and past services',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _kTextMuted,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => context.push(Routes.allServices),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _kBadgeBg,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDDE3FB), width: 1),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 20,
                color: _kBrandBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    final isSelected = _selectedTab == label;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedTab = label);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? _kBrandBlue : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _kBrandBlue : _kBorderLight,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _kBrandBlue.withOpacity(0.24),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : _kTextMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedCard({
    required String title,
    required String provider,
    required String date,
    required String price,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF047857),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            provider,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12,
              color: _kTextMuted,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: const TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 11.5,
                  color: _kTextMuted,
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
