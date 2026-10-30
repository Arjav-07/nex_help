import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';

/// Full-page Google Business / Place Listing style Shop Profile Screen.
/// Contains swipeable image carousel, Google-style header, action bar (Call, Directions,
/// Save, Share), physical street address with map preview, expandable weekly opening hours,
/// multi-staff team specialists working at the shop, services menu, amenities & highlights,
/// and customer reviews breakdown.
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

  final PageController _carouselCtrl = PageController();
  int _currentPhotoIndex = 0;
  bool _isHoursExpanded = false;
  bool _isBookmarked = false;
  String _staffFilter = 'all'; // 'all', 'available', 'busy'

  // Image Carousel Photos (Storefront, Workshop, Team, Testing Bench, Inventory)
  final List<_ShopPhotoItem> _photos = const [
    _ShopPhotoItem(
      url:
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&auto=format&fit=crop',
      title: 'Storefront & Service Desk',
      category: 'Storefront',
    ),
    _ShopPhotoItem(
      url:
          'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&auto=format&fit=crop',
      title: 'Wiring Diagnostic Workshop Bench',
      category: 'Workshop',
    ),
    _ShopPhotoItem(
      url:
          'https://images.unsplash.com/photo-1544717305-2782549b5136?w=800&auto=format&fit=crop',
      title: 'Specialists & Technicians on Duty',
      category: 'Team',
    ),
    _ShopPhotoItem(
      url:
          'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=800&auto=format&fit=crop',
      title: 'Testing Multimeters & Calibration Tools',
      category: 'Equipment',
    ),
    _ShopPhotoItem(
      url:
          'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?w=800&auto=format&fit=crop',
      title: 'Polycab Cables & Genuine Spare Inventory',
      category: 'Inventory',
    ),
  ];

  // Team Specialists Working at this Shop (6 Staff Members)
  final List<_ShopTechnician> _teamMembers = const [
    _ShopTechnician(
      id: 'rajesh_kumar',
      name: 'Rajesh Kumar',
      role: 'Senior Lead Electrician & Inspector',
      experience: '8+ Years Exp',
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
      experience: '11+ Years Exp',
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
      experience: '5+ Years Exp',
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
      experience: '6+ Years Exp',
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
      experience: '4+ Years Exp',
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
      experience: '7+ Years Exp',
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

  // Shop Services Offered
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

  // Google-Style Highlights / Amenities
  final List<String> _amenities = const [
    'On-site repair visits',
    'Same-day emergency dispatch',
    'Certified Fluke & Bosch tools',
    'Official GST Tax Invoice',
    'Wheelchair accessible entrance',
    'Free parking in front of shop',
    'Accepts UPI, Cards & Cash',
    '30-Day direct shop warranty',
  ];

  @override
  void dispose() {
    _carouselCtrl.dispose();
    super.dispose();
  }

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
              'Official Workshop Desk • 6 Specialists on Duty',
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
                          content: Text('Dialing $contactName at $phone...'),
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

  void _openDirections() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening Google Maps route: 1.8 km (approx. 6 mins drive via Ring Rd)'),
        behavior: SnackBarBehavior.floating,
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

            // Scrollable Google-Style Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Swipeable Image Carousel with Photo Counter & Category Badge
                    _buildImageCarousel(),

                    const SizedBox(height: 12),

                    // 2. Google-Style Overview & Identity Card
                    _buildGoogleOverviewCard(),

                    const SizedBox(height: 12),

                    // 3. Google Action Bar (Call, Directions, Save, Share, Chat)
                    _buildGoogleActionBar(),

                    const SizedBox(height: 12),

                    // 4. Physical Street Address & Map Preview Card
                    _buildAddressAndMapCard(),

                    const SizedBox(height: 12),

                    // 5. Expandable Weekly Opening Hours (Google Schedule)
                    _buildBusinessHoursCard(),

                    const SizedBox(height: 14),

                    // 6. Specialists & Technicians (6 Staff Members Working Here)
                    _buildStaffSection(filteredStaff),

                    const SizedBox(height: 14),

                    // 7. Shop Services & Pricing Menu
                    _buildShopServicesSection(),

                    const SizedBox(height: 14),

                    // 8. Google-Style Amenities & Business Highlights
                    _buildAmenitiesSection(),

                    const SizedBox(height: 14),

                    // 9. Google Customer Reviews & Rating Breakdown
                    _buildReviewsSection(),

                    const SizedBox(height: 96), // Padding for sticky bottom CTA
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Sticky Bottom Booking Bar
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
                  'Verified Workshop • 6 Staff Members',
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

  // ── 2. Swipeable Image Carousel with Google Photo Counter ─────────────────

  Widget _buildImageCarousel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // PageView of Photos
            PageView.builder(
              controller: _carouselCtrl,
              itemCount: _photos.length,
              onPageChanged: (idx) {
                setState(() => _currentPhotoIndex = idx);
              },
              itemBuilder: (context, index) {
                final photo = _photos[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      photo.url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: _kBadgeBg,
                        child: const Center(
                          child: Icon(
                            Icons.storefront_rounded,
                            size: 48,
                            color: _kBrandBlue,
                          ),
                        ),
                      ),
                    ),
                    // Gradient overlay
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.45, 1.0],
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.transparent,
                              Colors.black.withOpacity(0.75),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Caption
                    Positioned(
                      bottom: 12,
                      left: 14,
                      right: 14,
                      child: Text(
                        photo.title,
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            // Google-style Photo Counter Pill (Top-Right)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.photo_library_outlined, size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      '${_currentPhotoIndex + 1}/${_photos.length} Photos',
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Top-Left Category Tag
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 13, color: _kBrandBlue),
                    const SizedBox(width: 4),
                    Text(
                      _photos[_currentPhotoIndex].category,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: _kBrandBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Carousel Dot Indicators
            Positioned(
              bottom: 12,
              right: 14,
              child: Row(
                children: List.generate(_photos.length, (i) {
                  final isActive = i == _currentPhotoIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(left: 4),
                    width: isActive ? 16 : 6,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Google Overview & Identity Card ─────────────────────────────────────

  Widget _buildGoogleOverviewCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shop Name & Google Verification Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.shopName,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: _kTextDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: _kBrandBlue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Electrical Repair Shop • Electrical Contractor • Inverter Specialist',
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
            ],
          ),

          const SizedBox(height: 10),

          // Rating Score Display & Count
          Row(
            children: [
              const Text(
                '4.9',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                ),
              ),
              const SizedBox(width: 5),
              Row(
                children: List.generate(5, (i) {
                  return const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: Color(0xFFF59E0B),
                  );
                }),
              ),
              const SizedBox(width: 6),
              const Text(
                '(482 Google & NexHelp reviews)',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _kBrandBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // Live Open Status & Active Staff on Duty
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Open Now',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF047857),
                    ),
                  ),
                  const Text(
                    ' • Closes 9:30 PM',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: _kTextMuted,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.groups_rounded, size: 14, color: _kBrandBlue),
                    SizedBox(width: 4),
                    Text(
                      '6 Staff on Duty',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11,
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
    );
  }

  // ── 4. Google Action Bar (Call, Directions, Save, Share, Chat) ─────────────

  Widget _buildGoogleActionBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(
            icon: Icons.call_rounded,
            label: 'Call',
            onTap: () => _callShop(),
          ),
          _buildActionButton(
            icon: Icons.directions_rounded,
            label: 'Directions',
            onTap: _openDirections,
          ),
          _buildActionButton(
            icon: _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            label: 'Save',
            color: _isBookmarked ? _kBrandBlue : null,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isBookmarked = !_isBookmarked);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isBookmarked ? 'Shop saved!' : 'Shop removed from saved.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          _buildActionButton(
            icon: Icons.share_outlined,
            label: 'Share',
            onTap: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Shop Google & NexHelp profile link copied!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          _buildActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Chat',
            onTap: () => context.push(Routes.chatDetail),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _kBadgeBg,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFDDE3FB), width: 1),
            ),
            child: Icon(
              icon,
              size: 20,
              color: color ?? _kBrandBlue,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _kTextDark,
            ),
          ),
        ],
      ),
    );
  }

  // ── 5. Physical Street Address & Map Card (Google Maps style) ──────────────

  Widget _buildAddressAndMapCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Pin icon & Title
          Row(
            children: const [
              Icon(Icons.location_on_rounded, size: 20, color: _kBrandBlue),
              SizedBox(width: 8),
              Text(
                'Address & Location',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Street Address
          const Text(
            'Shop No. 12–14, Ground Floor, Shivalik Business Complex,\nNear Reliance Smart Bazaar, Ring Road, Surat, Gujarat 395002',
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _kTextDark,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),

          // Plus Code & Landmark
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Plus Code: 8J2V+4X Surat',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: _kTextMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '• Near Ring Road Flyover',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 11,
                  color: _kTextMuted,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Map Preview Graphic Card with Route Button
          Container(
            height: 130,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?w=600&auto=format&fit=crop',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.black.withOpacity(0.25),
                    ),
                  ),
                ),
                // Center Map Marker
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 8),
                      ],
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: _kBrandBlue,
                      size: 24,
                    ),
                  ),
                ),
                // Distance & Direction CTA
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.directions_car_rounded, size: 14, color: _kBrandBlue),
                            SizedBox(width: 4),
                            Text(
                              '1.8 km • 6 min drive',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _kTextDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: _openDirections,
                        icon: const Icon(Icons.near_me_rounded, size: 14, color: Colors.white),
                        label: const Text(
                          'Open Route',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kBrandBlue,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 6. Expandable Weekly Opening Hours (Google Schedule) ───────────────────

  Widget _buildBusinessHoursCard() {
    final schedule = [
      {'day': 'Monday', 'hours': '8:00 AM – 9:30 PM', 'isToday': true},
      {'day': 'Tuesday', 'hours': '8:00 AM – 9:30 PM', 'isToday': false},
      {'day': 'Wednesday', 'hours': '8:00 AM – 9:30 PM', 'isToday': false},
      {'day': 'Thursday', 'hours': '8:00 AM – 9:30 PM', 'isToday': false},
      {'day': 'Friday', 'hours': '8:00 AM – 9:30 PM', 'isToday': false},
      {'day': 'Saturday', 'hours': '8:00 AM – 9:30 PM', 'isToday': false},
      {'day': 'Sunday', 'hours': '9:00 AM – 8:00 PM', 'isToday': false},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _isHoursExpanded = !_isHoursExpanded);
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 18, color: _kBrandBlue),
                const SizedBox(width: 8),
                const Text(
                  'Opening Hours',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                  ),
                ),
                const Spacer(),
                const Text(
                  'Today: 8 AM – 9:30 PM',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF047857),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _isHoursExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: _kTextMuted,
                ),
              ],
            ),
          ),
          if (_isHoursExpanded) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Column(
              children: schedule.map((item) {
                final isToday = item['isToday'] as bool;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['day'] as String,
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday ? _kBrandBlue : _kTextDark,
                        ),
                      ),
                      Text(
                        item['hours'] as String,
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday ? _kBrandBlue : _kTextMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ── 7. Team & Specialists Section (6 Staff Working Here) ───────────────────

  Widget _buildStaffSection(List<_ShopTechnician> staff) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Specialists Working at this Shop',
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
                      '6 certified electricians on staff • Pick a specialist',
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
                  '6 Staff',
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

          // Filter Pills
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with Online dot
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

                    // Rating Badge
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

  // ── 8. Shop Services & Rates Menu ──────────────────────────────────────────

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
                'Services & Rate Card',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Transparent Rates',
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

  // ── 9. Google-Style Amenities & Highlights ─────────────────────────────────

  Widget _buildAmenitiesSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.check_circle_outline_rounded, size: 18, color: _kBrandBlue),
              SizedBox(width: 8),
              Text(
                'Highlights & Offerings',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _amenities.map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_rounded, size: 13, color: Color(0xFF059669)),
                    const SizedBox(width: 5),
                    Text(
                      item,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _kTextDark,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── 10. Google Customer Reviews & Rating Breakdown ─────────────────────────

  Widget _buildReviewsSection() {
    final reviews = [
      {
        'author': 'Hardik Shah',
        'rating': 5.0,
        'date': '3 days ago',
        'text':
            'Rajesh Kumar from Voltaic was at our house in 25 mins. Solved an old MCB tripping issue without unnecessary wall chipping. Outstanding shop with polite electricians!',
      },
      {
        'author': 'Sneha Patel',
        'rating': 5.0,
        'date': '1 week ago',
        'text':
            'Rahul repaired our inverter backup setup. Very neat work, clear bill, and genuine Polycab parts provided directly from their shop.',
      },
      {
        'author': 'Manish K. Vora',
        'rating': 5.0,
        'date': '2 weeks ago',
        'text':
            'Great workshop on Ring Road. They have multiple electricians so you never have to wait hours for emergency short circuits.',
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
                'Customer Reviews',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                '482 Total',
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

          // Google Review Breakdown Bars
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
            ),
            child: Row(
              children: [
                Column(
                  children: const [
                    Text(
                      '4.9',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: _kTextDark,
                      ),
                    ),
                    Text(
                      '★★★★★',
                      style: TextStyle(fontSize: 13, color: Color(0xFFF59E0B)),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '482 ratings',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 10.5,
                        color: _kTextMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      _buildRatingBar('5', 0.88),
                      _buildRatingBar('4', 0.10),
                      _buildRatingBar('3', 0.02),
                      _buildRatingBar('2', 0.00),
                      _buildRatingBar('1', 0.00),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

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
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: _kBadgeBg,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                (r['author'] as String)[0],
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: _kBrandBlue,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                              Row(
                                children: List.generate(5, (i) {
                                  return const Icon(
                                    Icons.star_rounded,
                                    size: 12,
                                    color: Color(0xFFF59E0B),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ],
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
                  const SizedBox(height: 8),
                  Text(
                    r['text'] as String,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                      height: 1.35,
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

  Widget _buildRatingBar(String star, double fraction) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        children: [
          Text(
            star,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _kTextMuted,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 5,
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 11. Sticky Bottom Booking Bar ──────────────────────────────────────────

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

class _ShopPhotoItem {
  final String url;
  final String title;
  final String category;

  const _ShopPhotoItem({
    required this.url,
    required this.title,
    required this.category,
  });
}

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
