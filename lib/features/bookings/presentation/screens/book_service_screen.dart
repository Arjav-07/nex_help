import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';
import 'package:consumer_app/features/location/presentation/widgets/choose_location_sheet.dart';

class BookServiceScreen extends ConsumerStatefulWidget {
  final String? serviceId;
  final String? serviceTitle;
  final String? category;
  final int? price;
  final String? technician;

  const BookServiceScreen({
    super.key,
    this.serviceId,
    this.serviceTitle,
    this.category,
    this.price,
    this.technician,
  });

  @override
  ConsumerState<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends ConsumerState<BookServiceScreen> {
  // Theme tokens matching service_detail_screen.dart exactly
  static const Color _kBrandBlue = Color(0xFF0256F7);
  static const Color _kTextDark = Color(0xFF111827);
  static const Color _kTextMuted = Color(0xFF6B7280);
  static const Color _kBorderLight = Color(0xFFE5E7EB);
  static const Color _kBadgeBg = Color(0xFFEEF2FF);
  static const Color _kBgColor = Color(0xFFF5F2EC);

  final TextEditingController _issueCtrl = TextEditingController(
    text:
        'Short circuit in main hall switchboard causing MCB to trip repeatedly since yesterday evening. Need prompt inspection and replacement.',
  );

  final List<String> _quickSuggestions = [
    '+ MCB Tripping',
    '+ Sparking / Burning smell',
    '+ Concealed Wiring',
    '+ Meter Board Fault',
  ];

  final List<String> _samplePhotos = [
    'https://images.unsplash.com/photo-1544717305-2782549b5136?w=400&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=400&auto=format&fit=crop',
  ];

  @override
  void dispose() {
    _issueCtrl.dispose();
    super.dispose();
  }

  void _addSuggestion(String suggestion) {
    HapticFeedback.selectionClick();
    final clean = suggestion.replaceFirst('+ ', '');
    setState(() {
      if (_issueCtrl.text.isEmpty) {
        _issueCtrl.text = clean;
      } else {
        _issueCtrl.text = '${_issueCtrl.text.trim()}, $clean.';
      }
    });
  }

  void _removePhoto(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _samplePhotos.removeAt(index);
    });
  }

  void _addMorePhoto() {
    HapticFeedback.lightImpact();
    if (_samplePhotos.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 5 photos allowed.')),
      );
      return;
    }
    setState(() {
      _samplePhotos.add(
        'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400&auto=format&fit=crop',
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo added to diagnosis report!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submitServiceRequest() {
    HapticFeedback.heavyImpact();
    final technicianName = widget.technician ?? 'Rajesh Kumar (Voltaic Electric)';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        title: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 26),
            SizedBox(width: 10),
            Text(
              'Request Sent!',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: _kTextDark,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your service request has been assigned to $technicianName.',
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 14,
                color: _kTextMuted,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _kBadgeBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDE3FB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Booking ID: #HM-2024-8841',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _kBrandBlue,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Estimated Arrival: Today ~ 11:05 AM (30 mins)',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: _kTextDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go(Routes.home);
            },
            child: const Text(
              'Back to Home',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontWeight: FontWeight.w700,
                color: _kTextMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push(Routes.chatDetail);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBrandBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Live Chat with Pro',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeLocation = ref.watch(selectedLocationProvider);
    final serviceTitle = widget.serviceTitle ?? 'Wiring Work';
    final category = widget.category ?? 'Electrician';
    final technicianName = widget.technician ?? 'Rajesh Kumar • Voltaic Electric';
    final price = widget.price ?? 449;

    return Scaffold(
      backgroundColor: _kBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top App Bar (matching service_detail_screen) ────────────────
            _buildTopAppBar(context, serviceTitle, category),

            // ── Scrollable Form Body ──────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 1. Selected Provider & Service Card ───────────────
                    _buildSelectedProviderCard(
                      serviceTitle: serviceTitle,
                      category: category,
                      technicianName: technicianName,
                      price: price,
                    ),

                    const SizedBox(height: 16),

                    // ── 2. Service Location Section ───────────────────────
                    _buildLocationSection(activeLocation),

                    const SizedBox(height: 16),

                    // ── 3. Issue Details Section ──────────────────────────
                    _buildIssueDetailsSection(),

                    const SizedBox(height: 16),

                    // ── 4. Add Diagnosis Photos Section ───────────────────
                    _buildPhotosSection(),

                    const SizedBox(height: 16),

                    // ── 5. Inspection & Booking Summary ───────────────────
                    _buildSummaryCard(
                      serviceTitle: serviceTitle,
                      technicianName: technicianName,
                      price: price,
                    ),

                    const SizedBox(height: 20),

                    // ── 6. Primary Action CTA Button ──────────────────────
                    _buildCtaButton(),

                    const SizedBox(height: 10),

                    // Disclaimer
                    const Center(
                      child: Text(
                        'By continuing, you agree to NexHelp\'s Safety Guidelines and Standard Repair Terms.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11,
                          color: _kTextMuted,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top App Bar ────────────────────────────────────────────────────────────

  Widget _buildTopAppBar(
    BuildContext context,
    String serviceTitle,
    String category,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: _kBgColor,
      ),
      child: Row(
        children: [
          // Circular Back Button matching service_detail_screen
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
                const Text(
                  'Book Service',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 1.5),
                Text(
                  '$serviceTitle • Step 1 of 2',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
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

          // Guaranteed Pill Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _kBadgeBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDDE3FB), width: 1),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 14,
                  color: _kBrandBlue,
                ),
                SizedBox(width: 4),
                Text(
                  'Guaranteed',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _kBrandBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 1. Selected Provider & Service Card ────────────────────────────────────

  Widget _buildSelectedProviderCard({
    required String serviceTitle,
    required String category,
    required String technicianName,
    required int price,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with Online Green Dot
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      'https://images.unsplash.com/photo-1544717305-2782549b5136?w=200&auto=format&fit=crop',
                      width: 58,
                      height: 58,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 58,
                        height: 58,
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
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Category Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _kBadgeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: _kBrandBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),

                        // Selected Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF047857),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Selected Pro',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),

                        // Change Button
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Change',
                            style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _kBrandBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      serviceTitle,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _kTextDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onTap: () => context.push(
                        '${Routes.shopProfile}?id=voltaic_electricals&name=${Uri.encodeComponent("Voltaic Electricals & Engineering Hub")}',
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              technicianName,
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _kBrandBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 9.5,
                            color: _kBrandBlue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // Trust Badge & Rating Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.verified_rounded,
                    size: 15,
                    color: _kBrandBlue,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Police Verified & Certified Pro',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _kTextMuted,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Color(0xFFF59E0B),
                    ),
                    SizedBox(width: 3),
                    Text(
                      '4.9 (1.2k+)',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _kTextDark,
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

  // ── 2. Service Location Section ────────────────────────────────────────────

  Widget _buildLocationSection(dynamic activeLocation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.location_on_rounded,
                  size: 17,
                  color: _kBrandBlue,
                ),
                SizedBox(width: 6),
                Text(
                  'Service Location *',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => ChooseLocationSheet.show(context),
              child: const Text(
                'Saved Address',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _kBrandBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Address Card
        Container(
          padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _kBadgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.home_rounded,
                      size: 20,
                      color: _kBrandBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              activeLocation.title.isNotEmpty
                                  ? activeLocation.title
                                  : 'Home (Primary)',
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: _kTextDark,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Active',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF047857),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          activeLocation.fullAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: _kTextMuted,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Landmark Note
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.near_me_outlined,
                      size: 14,
                      color: _kBrandBlue,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Near Reliance Smart Bazaar, Wing B - Lift Available',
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

              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('GPS coordinates calibrated!'),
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
                              Icons.my_location_rounded,
                              size: 14,
                              color: _kTextDark,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Use GPS Current',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _kTextDark,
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
                      onTap: () => context.push(Routes.mapPicker),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _kBadgeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFDDE3FB), width: 1),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.add_location_alt_outlined,
                              size: 15,
                              color: _kBrandBlue,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '+ Add Address',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _kBrandBlue,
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
      ],
    );
  }

  // ── 3. Issue Details Section ───────────────────────────────────────────────

  Widget _buildIssueDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: Color(0xFFD97706),
                ),
                SizedBox(width: 6),
                Text(
                  'Issue Details *',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            const Text(
              'Required',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _kTextMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Tell the specialist what needs repair, symptoms, or installation scope:',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 12,
            color: _kTextMuted,
          ),
        ),
        const SizedBox(height: 10),

        // Multi-line Text Box
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _issueCtrl,
                maxLines: 4,
                style: const TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13,
                  color: _kTextDark,
                  height: 1.4,
                ),
                decoration: const InputDecoration(
                  filled: false,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Describe the issue or repair needed...',
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_issueCtrl.text.length} / 500',
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11,
                    color: _kTextMuted,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Quick Suggestions Chips
        const Text(
          'Quick Suggestions:',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: _kTextMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickSuggestions.map((s) {
            return GestureDetector(
              onTap: () => _addSuggestion(s),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6.5,
                ),
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDDE3FB)),
                ),
                child: Text(
                  s,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _kBrandBlue,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── 4. Add Diagnosis Photos Section ────────────────────────────────────────

  Widget _buildPhotosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.photo_camera_back_outlined,
                  size: 18,
                  color: _kBrandBlue,
                ),
                SizedBox(width: 6),
                Text(
                  'Add Photos',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            Row(
              children: const [
                Icon(
                  Icons.bolt_rounded,
                  size: 14,
                  color: Color(0xFF059669),
                ),
                SizedBox(width: 2),
                Text(
                  'Helps quick diagnosis',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF059669),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Upload clear snapshots of switchboard, fuse box, or damaged parts so the technician brings exact replacement items.',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 12,
            color: _kTextMuted,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 12),

        // Photo Thumbnails Row
        Row(
          children: [
            ..._samplePhotos.asMap().entries.map((entry) {
              final idx = entry.key;
              final url = entry.value;

              return Container(
                width: 76,
                height: 76,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  image: DecorationImage(
                    image: NetworkImage(url),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 5,
                      left: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${idx + 1}/5',
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: GestureDetector(
                        onTap: () => _removePhoto(idx),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1E293B),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Add More Card
            GestureDetector(
              onTap: _addMorePhoto,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFDDE3FB),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 22,
                      color: _kBrandBlue,
                    ),
                    SizedBox(height: 4),
                    Text(
                      '+ Add More',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _kBrandBlue,
                      ),
                    ),
                    Text(
                      '≤ 5MB',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 8,
                        color: _kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 5. Inspection & Booking Summary ────────────────────────────────────────

  Widget _buildSummaryCard({
    required String serviceTitle,
    required String technicianName,
    required int price,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Inspection & Booking\nSummary',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  height: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Transparent\nPricing',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF047857),
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Detail rows
          _buildSummaryRow('Service Scope', 'Residential $serviceTitle & Diagnostics'),
          const SizedBox(height: 8),
          _buildSummaryRow('Lead Specialist', technicianName),
          const SizedBox(height: 8),
          _buildSummaryRow('Standard Pricing', '₹$price Fixed Inspection'),

          const SizedBox(height: 14),

          // Guarantee badge banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0E7FF)),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.verified_user_rounded,
                  size: 18,
                  color: _kBrandBlue,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Includes 30-day rework warranty & police-verified specialist guarantee.',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 11.5,
                      color: _kTextDark,
                      height: 1.25,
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

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'SFPro',
            fontSize: 12,
            color: _kTextMuted,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _kTextDark,
            ),
          ),
        ),
      ],
    );
  }

  // ── 6. Primary Action CTA Button ───────────────────────────────────────────

  Widget _buildCtaButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _submitServiceRequest,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kBrandBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: _kBrandBlue.withOpacity(0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.calendar_month_rounded, size: 19, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Send Service Request',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
