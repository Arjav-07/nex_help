import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';

/// Full-page Shop Profile Screen where multiple specialists and technicians work.
/// Features shop credentials, live team availability, shop service catalog,
/// customer reviews, and individual specialist booking.
class ShopProfileScreen extends StatefulWidget {
  final String shopId;
  final String shopName;

  const ShopProfileScreen({
    super.key,
    this.shopId = 'voltaic_electricals',
    this.shopName = 'Voltaic Electricals & Engineering Hub',
  });

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  // Theme tokens matching service_detail_screen.dart
  static const Color _kBrandBlue = Color(0xFF0256F7);
  static const Color _kTextDark = Color(0xFF111827);
  static const Color _kTextMuted = Color(0xFF6B7280);
  static const Color _kBorderLight = Color(0xFFE5E7EB);
  static const Color _kBadgeBg = Color(0xFFEEF2FF);
  static const Color _kBgColor = Color(0xFFF5F2EC);

  String _staffFilter = 'all'; // 'all', 'available', 'busy'
  bool _isBookmarked = false;

  final List<_ShopTechnician> _teamMembers = const [
    _ShopTechnician(
      id: 'rajesh_kumar',
      name: 'Rajesh Kumar',
      role: 'Senior Lead Electrician & Inspector',
      experience: '8+ Years',
      rating: 4.9,
      reviews: 184,
      isAvailable: true,
      statusText: 'Available Now',
      phone: '+91 98250 14820',
      avatarUrl:
          'https://images.unsplash.com/photo-1544717305-2782549b5136?w=300&auto=format&fit=crop',
      specialties: ['Concealed Wiring', 'MCB Tripping', 'Safety Audit'],
    ),
    _ShopTechnician(
      id: 'r_sharma',
      name: 'R. Sharma',
      role: 'High-Voltage Specialist & Rewiring Expert',
      experience: '11+ Years',
      rating: 4.8,
      reviews: 240,
      isAvailable: true,
      statusText: 'Available Now',
      phone: '+91 98982 33411',
      avatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300&auto=format&fit=crop',
      specialties: ['Distribution Boards', 'Short Circuit Tracing', '3-Phase'],
    ),
    _ShopTechnician(
      id: 'rahul_k',
      name: 'Rahul K.',
      role: 'Inverter & Appliance Specialist',
      experience: '5+ Years',
      rating: 4.7,
      reviews: 112,
      isAvailable: false,
      statusText: 'On Job (Free in 45m)',
      phone: '+91 97241 88523',
      avatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=300&auto=format&fit=crop',
      specialties: ['Inverter Backup', 'Smart Doorbells', 'Ceiling Fans'],
    ),
    _ShopTechnician(
      id: 'vikram_m',
      name: 'Vikram M.',
      role: 'Lighting & False Ceiling Technician',
      experience: '6+ Years',
      rating: 4.9,
      reviews: 96,
      isAvailable: true,
      statusText: 'Available Now',
      phone: '+91 98244 55102',
      avatarUrl:
          'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=300&auto=format&fit=crop',
      specialties: ['Chandelier Setup', 'LED Strip Wiring', 'False Ceiling'],
    ),
    _ShopTechnician(
      id: 'suresh_p',
      name: 'Suresh Prajapati',
      role: 'Switchboard & Socket Specialist',
      experience: '4+ Years',
      rating: 4.8,
      reviews: 130,
      isAvailable: true,
      statusText: 'Available Now',
      phone: '+91 98791 22489',
      avatarUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=300&auto=format&fit=crop',
      specialties: ['Switch Replacement', 'Earthing Faults', 'Power Outlets'],
    ),
    _ShopTechnician(
      id: 'anil_s',
      name: 'Anil Solanki',
      role: 'Emergency Breakdown Specialist',
      experience: '7+ Years',
      rating: 4.9,
      reviews: 175,
      isAvailable: false,
      statusText: 'On Call (Emergency)',
      phone: '+91 99099 33714',
      avatarUrl:
          'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=300&auto=format&fit=crop',
      specialties: ['Emergency Spares', 'Main Line Faults', 'Fuse Breakdown'],
    ),
  ];

  final List<_ShopServiceItem> _shopServices = const [
    _ShopServiceItem(
      title: 'Residential Wiring & Load Testing',
      price: 449,
      duration: '45 – 90 mins',
      category: 'Diagnostics',
    ),
    _ShopServiceItem(
      title: 'Switch & Socket Repair / Fitting',
      price: 199,
      duration: '30 mins',
      category: 'Switchgear',
    ),
    _ShopServiceItem(
      title: 'Ceiling Fan Installation & Repair',
      price: 249,
      duration: '30 – 45 mins',
      category: 'Appliance',
    ),
    _ShopServiceItem(
      title: 'Inverter & Battery Optimization',
      price: 349,
      duration: '45 mins',
      category: 'Backup Power',
    ),
    _ShopServiceItem(
      title: 'MCB Tripping Calibration & Audit',
      price: 299,
      duration: '40 mins',
      category: 'Safety',
    ),
  ];

  void _bookWithTechnician(String technicianName, [String? serviceTitle, int? price]) {
    final title = serviceTitle ?? 'Wiring Work';
    final servicePrice = price ?? 449;

    context.push(
      '${Routes.bookService}?id=wiring_work&title=${Uri.encodeComponent(title)}&category=Electrician&price=$servicePrice&technician=${Uri.encodeComponent(technicianName)}',
    );
  }

  void _callShop([String phone = '+91 98250 14820', String contactName = 'Voltaic Desk']) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: _kBadgeBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: _kBrandBlue,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Call $contactName',
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _kTextDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              phone,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _kBrandBlue,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Official Shop Help Desk • 6 Staff Technicians on Duty',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 12,
                color: _kTextMuted,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: const BorderSide(color: _kBorderLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontWeight: FontWeight.w600,
                        color: _kTextDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Calling $contactName at $phone...'),
                          backgroundColor: _kBrandBlue,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.call_rounded, size: 18, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Call Now',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredStaff = _teamMembers.where((m) {
      if (_staffFilter == 'available') return m.isAvailable;
      if (_staffFilter == 'busy') return !m.isAvailable;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: _kBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            _buildTopNavBar(),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Cover Photo & Shop Header Banner
                    _buildShopHeroBanner(),

                    const SizedBox(height: 12),

                    // 2. Shop Metrics (6 Active Staff, 1840+ Completed, etc.)
                    _buildShopMetricsGrid(),

                    const SizedBox(height: 14),

                    // 3. Team & Specialists Section (Core Feature: Multiple People Working Here)
                    _buildStaffSection(filteredStaff),

                    const SizedBox(height: 14),

                    // 4. Shop Services Offered
                    _buildShopServicesSection(),

                    const SizedBox(height: 14),

                    // 5. About Shop & Verification Credentials
                    _buildAboutAndCredentialsSection(),

                    const SizedBox(height: 14),

                    // 6. Verified Customer Reviews
                    _buildReviewsSection(),

                    const SizedBox(height: 90), // Spacing for sticky bottom bar
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Sticky Bottom Bar
      bottomSheet: _buildStickyBottomBar(),
    );
  }

  // ── 1. Top Navigation Bar ──────────────────────────────────────────────────

  Widget _buildTopNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: _kBgColor,
      ),
      child: Row(
        children: [
          // Circular Back Button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: _kBorderLight, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                size: 24,
                color: _kTextDark,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.shopName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 1.5),
                const Text(
                  'Service Workshop • 6 Certified Staff',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _kTextMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Share Button
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Shop link copied to clipboard!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: _kBorderLight, width: 1),
              ),
              child: const Icon(
                Icons.share_outlined,
                size: 18,
                color: _kTextDark,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Bookmark Button
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isBookmarked = !_isBookmarked);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isBookmarked
                        ? 'Saved ${widget.shopName} to favorites!'
                        : 'Removed from favorites.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: _kBorderLight, width: 1),
              ),
              child: Icon(
                _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                size: 19,
                color: _isBookmarked ? _kBrandBlue : _kTextDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. Shop Hero Banner Card ───────────────────────────────────────────────

  Widget _buildShopHeroBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover Image with Badges
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                child: AspectRatio(
                  aspectRatio: 2.1,
                  child: Image.network(
                    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&auto=format&fit=crop',
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: _kBadgeBg,
                      child: const Center(
                        child: Icon(Icons.storefront_rounded, size: 48, color: _kBrandBlue),
                      ),
                    ),
                  ),
                ),
              ),

              // Overlay Gradient
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.5, 1.0],
                      colors: [
                        Colors.black.withOpacity(0.15),
                        Colors.transparent,
                        Colors.black.withOpacity(0.65),
                      ],
                    ),
                  ),
                ),
              ),

              // Verified Shop Badge Top-Left
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, size: 14, color: _kBrandBlue),
                      SizedBox(width: 4),
                      Text(
                        'Authorized Service Hub',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _kBrandBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Open Now Badge Top-Right
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Open Now • Till 9:30 PM',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Bottom Overlay: Location Info
              Positioned(
                bottom: 12,
                left: 14,
                right: 14,
                child: Row(
                  children: const [
                    Icon(Icons.location_on_rounded, size: 15, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Ring Road, Surat • 1.8 km away',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 4),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Shop Header Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shop Avatar
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _kBadgeBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFDDE3FB), width: 1.5),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.electrical_services_rounded,
                          color: _kBrandBlue,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Shop Name & Rating
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.shopName,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _kTextDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _kBadgeBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: Color(0xFFF59E0B),
                                    ),
                                    SizedBox(width: 2.5),
                                    Text(
                                      '4.9',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: _kTextDark,
                                      ),
                                    ),
                                    Text(
                                      ' (480 reviews)',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w500,
                                        color: _kTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                '• 1,840+ Jobs',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _kTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),

                // Shop Action Row: Call Desk, Directions, Chat
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _callShop(),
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
                              Icon(Icons.call_rounded, size: 15, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'Call Desk',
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Opening Google Maps navigation to Ring Road shop...'),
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
                              Icon(Icons.near_me_outlined, size: 15, color: _kTextDark),
                              SizedBox(width: 6),
                              Text(
                                'Directions',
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
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => context.push(Routes.chatDetail),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 42,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _kBadgeBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: _kBrandBlue,
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. Shop Metrics Grid ───────────────────────────────────────────────────

  Widget _buildShopMetricsGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.groups_rounded,
                  label: 'Team Size',
                  value: '6 Specialists',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.task_alt_rounded,
                  label: 'Completed',
                  value: '1,840+ Jobs',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.shield_outlined,
                  label: 'Shop Guarantee',
                  value: '30 Days Assured',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.timer_outlined,
                  label: 'Avg Response',
                  value: '25 – 45 mins',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _kBadgeBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: _kBrandBlue),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: _kTextMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. Team & Specialists Section (Multiple Staff Working Here) ────────────

  Widget _buildStaffSection(List<_ShopTechnician> staff) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title & Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Specialists & Technicians',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _kTextDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '6 certified electricians working at this workshop',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12,
                        color: _kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '6 Active',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: _kBrandBlue,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Availability Filter Tabs
          Row(
            children: [
              _buildStaffFilterTab('All (6)', 'all'),
              const SizedBox(width: 8),
              _buildStaffFilterTab('Available Now (4)', 'available'),
              const SizedBox(width: 8),
              _buildStaffFilterTab('On Job (2)', 'busy'),
            ],
          ),

          const SizedBox(height: 12),

          // Team Member Cards
          ...staff.map((m) => _buildTeamMemberCard(m)),
        ],
      ),
    );
  }

  Widget _buildStaffFilterTab(String label, String value) {
    final isSelected = _staffFilter == value;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _staffFilter = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? _kBrandBlue : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? _kBrandBlue : _kBorderLight,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _kBrandBlue.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : _kTextMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildTeamMemberCard(_ShopTechnician m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar with status dot, Info, and Status Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with Online indicator
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      m.avatarUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 56,
                        height: 56,
                        color: _kBadgeBg,
                        child: const Icon(Icons.person, color: _kBrandBlue),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: m.isAvailable ? const Color(0xFF10B981) : const Color(0xFF6366F1),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Staff Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            m.name,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: _kTextDark,
                            ),
                          ),
                        ),
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: m.isAvailable
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: m.isAvailable
                                      ? const Color(0xFF047857)
                                      : const Color(0xFF6B21A8),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 3.5),
                              Text(
                                m.statusText,
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: m.isAvailable
                                      ? const Color(0xFF047857)
                                      : const Color(0xFF6B21A8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${m.role} • ${m.experience}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: _kTextMuted,
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Rating Pill
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: _kBadgeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: _kBrandBlue,
                              ),
                              const SizedBox(width: 2.5),
                              Text(
                                '${m.rating} (${m.reviews} jobs)',
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: _kBrandBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Specialties Tags
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: m.specialties.map((spec) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: Text(
                  spec,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: _kTextMuted,
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          // Actions: Direct Call & Book Specific Specialist
          Row(
            children: [
              // Call Icon
              GestureDetector(
                onTap: () => _callShop(m.phone, m.name),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 42,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _kBadgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.phone_rounded,
                    color: _kBrandBlue,
                    size: 17,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Book Specialist CTA
              Expanded(
                child: GestureDetector(
                  onTap: () => _bookWithTechnician(m.name),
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
                      children: [
                        const Icon(Icons.person_add_alt_1_rounded, size: 15, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          'Book ${m.name.split(" ").first}',
                          style: const TextStyle(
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
            ],
          ),
        ],
      ),
    );
  }

  // ── 5. Shop Services Offered ───────────────────────────────────────────────

  Widget _buildShopServicesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Services Offered by Workshop',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Standard Rates',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _kBrandBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(_shopServices.length, (idx) {
                final s = _shopServices[idx];
                final isLast = idx == _shopServices.length - 1;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _kBadgeBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.handyman_outlined,
                              size: 18,
                              color: _kBrandBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.title,
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _kTextDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${s.category} • ${s.duration}',
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 11,
                                    color: _kTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${s.price}',
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: _kTextDark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              GestureDetector(
                                onTap: () => _bookWithTechnician('Rajesh Kumar', s.title, s.price),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: _kBrandBlue,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Book',
                                    style: TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isLast) const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── 6. About Shop & Verification Credentials ───────────────────────────────

  Widget _buildAboutAndCredentialsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0E7FF), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.storefront_rounded, size: 20, color: _kBrandBlue),
              SizedBox(width: 8),
              Text(
                'About the Workshop',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Founded in 2016, Voltaic Electricals operates as a central hub with 6 full-time certified technicians. We maintain dedicated workshop testing racks, calibration multimeters, and carry certified copper conduit and MCBs for immediate repair on-site.',
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12,
              height: 1.35,
              color: _kTextMuted,
            ),
          ),
          const SizedBox(height: 14),

          // 3 Trust Badges
          Row(
            children: [
              Expanded(
                child: _buildTrustBadge(
                  Icons.local_police_outlined,
                  '100% Police\nVerified Staff',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTrustBadge(
                  Icons.shield_outlined,
                  '30-Day Direct\nShop Warranty',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTrustBadge(
                  Icons.receipt_long_outlined,
                  'GST Invoice\n& Transparent',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrustBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: _kBrandBlue),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _kTextDark,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // ── 7. Customer Reviews ────────────────────────────────────────────────────

  Widget _buildReviewsSection() {
    final reviews = [
      {
        'author': 'Hardik Shah',
        'rating': 5.0,
        'date': '3 days ago',
        'text':
            'Rajesh Kumar from Voltaic was at our house in 25 mins. Solved an old MCB tripping issue without unnecessary wall chipping. Fantastic shop service!',
      },
      {
        'author': 'Sneha Patel',
        'rating': 5.0,
        'date': '1 week ago',
        'text':
            'Rahul repaired our inverter backup setup. Very neat work, clear bill, and genuine spare parts provided.',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Customer Reviews for Workshop',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                '★ 4.9 Rating',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _kBrandBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...reviews.map((r) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        r['author'] as String,
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _kTextDark,
                        ),
                      ),
                      Text(
                        r['date'] as String,
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11,
                          color: _kTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(5, (i) {
                      return const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r['text'] as String,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 8. Sticky Bottom Bar ───────────────────────────────────────────────────

  Widget _buildStickyBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Desk Phone Icon Button
            GestureDetector(
              onTap: () => _callShop(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDE3FB)),
                ),
                child: const Icon(
                  Icons.phone_in_talk_rounded,
                  color: _kBrandBlue,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Book Next Available Specialist CTA
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _bookWithTechnician('Rajesh Kumar (Next Available)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBrandBlue,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_month_rounded, size: 18, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Book Next Available Specialist',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Models ───────────────────────────────────────────────────────────────────

class _ShopTechnician {
  final String id;
  final String name;
  final String role;
  final String experience;
  final double rating;
  final int reviews;
  final bool isAvailable;
  final String statusText;
  final String phone;
  final String avatarUrl;
  final List<String> specialties;

  const _ShopTechnician({
    required this.id,
    required this.name,
    required this.role,
    required this.experience,
    required this.rating,
    required this.reviews,
    required this.isAvailable,
    required this.statusText,
    required this.phone,
    required this.avatarUrl,
    required this.specialties,
  });
}

class _ShopServiceItem {
  final String title;
  final int price;
  final String duration;
  final String category;

  const _ShopServiceItem({
    required this.title,
    required this.price,
    required this.duration,
    required this.category,
  });
}
