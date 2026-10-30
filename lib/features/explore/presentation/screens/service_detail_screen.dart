import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';
import 'package:consumer_app/features/explore/data/services_catalog.dart';
import 'package:consumer_app/features/explore/models/service_models.dart';

/// Full-page Service Detail Screen matching the visual design and layout
/// of user mockups (Hero banner, 2x2 metric grid, Book CTA, What's Included,
/// Safety Commitment, and Popular Electricians Near Me).
class ServiceDetailScreen extends StatefulWidget {
  final ServiceItemModel? service;
  final String? serviceId;

  const ServiceDetailScreen({
    super.key,
    this.service,
    this.serviceId,
  });

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  late ServiceItemModel _service;

  // Royal blue theme color matching user mockups
  static const Color _kBrandBlue = Color(0xFF0256F7);
  static const Color _kTextDark = Color(0xFF111827);
  static const Color _kTextMuted = Color(0xFF6B7280);
  static const Color _kBorderLight = Color(0xFFE5E7EB);
  static const Color _kBadgeBg = Color(0xFFEEF2FF);

  @override
  void initState() {
    super.initState();
    _service = _resolveService();
  }

  ServiceItemModel _resolveService() {
    if (widget.service != null) {
      return widget.service!;
    }
    if (widget.serviceId != null) {
      for (final s in ServicesCatalog.allServices) {
        if (s.id == widget.serviceId) return s;
      }
    }
    // Default fallback to Wiring Work
    for (final s in ServicesCatalog.allServices) {
      if (s.id == 'wiring_work') return s;
    }
    return ServicesCatalog.allServices.first;
  }

  void _bookService([String? technicianName]) {
    final s = _service;
    final technicianParam = technicianName != null
        ? '&technician=${Uri.encodeComponent(technicianName)}'
        : '';
    context.push(
      '${Routes.bookService}?id=${s.id}&title=${Uri.encodeComponent(s.title)}&category=${Uri.encodeComponent(s.categoryName)}&price=${s.price}$technicianParam',
    );
  }

  void _showProviderProfile(_TechnicianProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    provider.avatarUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 64,
                      height: 64,
                      color: const Color(0xFFEFF6FF),
                      child: const Icon(Icons.person, color: _kBrandBlue),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              provider.name,
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _kTextDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: _kBrandBlue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        provider.company,
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _kBrandBlue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${provider.rating} (${provider.reviews} reviews)',
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _kTextDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _buildProfileStatRow(
                    Icons.workspace_premium_rounded,
                    'Experience',
                    '8+ Years in Electrical Engineering',
                  ),
                  const Divider(height: 18, color: Color(0xFFE2E8F0)),
                  _buildProfileStatRow(
                    Icons.security_rounded,
                    'Background',
                    '100% Police Verified & ISI Safety Certified',
                  ),
                  const Divider(height: 18, color: Color(0xFFE2E8F0)),
                  _buildProfileStatRow(
                    Icons.thumb_up_alt_rounded,
                    'Jobs Completed',
                    '1,420+ successful services (99.2% positive)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () {
                Navigator.pop(ctx);
                context.push(
                  '${Routes.shopProfile}?id=voltaic_electricals&name=${Uri.encodeComponent(provider.company)}',
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDE3FB)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.storefront_rounded, size: 16, color: _kBrandBlue),
                    SizedBox(width: 8),
                    Text(
                      'View Workshop & Team (6 Staff Members)',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _kBrandBlue,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 14, color: _kBrandBlue),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showCallSheet(provider);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: _kBorderLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Call Specialist',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
                      _bookService(provider.name);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kBrandBlue,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Book Specialist',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 14,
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
    );
  }

  Widget _buildProfileStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _kBrandBlue),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: _kTextDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showCallSheet(_TechnicianProvider provider) {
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
                Icons.phone_in_talk_rounded,
                color: _kBrandBlue,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Call ${provider.name}',
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _kTextDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              provider.phone,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _kBrandBlue,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${provider.company} • ${provider.isAvailable ? "Available Now" : "Busy (in 1 hr)"}',
              style: const TextStyle(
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
                          content: Text('Dialing ${provider.phone}...'),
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
    final s = _service;

    return Scaffold(
      backgroundColor: Color(0xFFF5F2EC),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopAppBar(s),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hero Image Banner Card
                    _buildHeroBanner(s),

                    // 2. Metrics & Primary CTA Card
                    _buildMetricsAndCtaBox(s),

                    const SizedBox(height: 8),

                    // 3. What's Included Section
                    _buildWhatsIncludedSection(s),

                    const SizedBox(height: 12),

                    // 4. Service & Safety Commitment Section
                    _buildSafetyCommitmentSection(),

                    const SizedBox(height: 12),

                    // 5. Popular Electricians Near Me Section
                    _buildPopularElectriciansSection(),

                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 1. Top App Bar ─────────────────────────────────────────────────────────

  Widget _buildTopAppBar(ServiceItemModel s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F2EC),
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
                  s.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                    color: _kTextDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 1.5),
                Text(
                  '${s.categoryName} • Diagnostics & Repair',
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

  // ── 2. Hero Image Banner Card ──────────────────────────────────────────────

  Widget _buildHeroBanner(ServiceItemModel s) {
    final heroHeadline = s.title.toLowerCase().contains('work')
        ? 'Residential ${s.title}'
        : 'Residential ${s.title} Work';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Hero Photo
            Image.network(
              s.imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFEFF6FF),
                child: const Center(
                  child: Icon(
                    Icons.electrical_services_rounded,
                    size: 48,
                    color: _kBrandBlue,
                  ),
                ),
              ),
            ),

            // Subtle dark overlay gradient for readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.45, 1.0],
                    colors: [
                      Colors.black.withOpacity(0.18),
                      Colors.black.withOpacity(0.25),
                      Colors.black.withOpacity(0.85),
                    ],
                  ),
                ),
              ),
            ),

            // Top Badges
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                    Icon(
                      Icons.bolt_rounded,
                      size: 14,
                      color: _kBrandBlue,
                    ),
                    SizedBox(width: 3.5),
                    Text(
                      'Verified Service',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _kBrandBlue,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _kBrandBlue.withOpacity(0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Text(
                  'Popular in Surat',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Bottom Hero Text Overlay
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heroHeadline,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.4,
                      shadows: [
                        Shadow(
                          color: Colors.black45,
                          blurRadius: 6,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.88),
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Metrics & Primary CTA Card ──────────────────────────────────────────

  Widget _buildMetricsAndCtaBox(ServiceItemModel s) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Row 1 of 2x2 Feature Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.star_rounded,
                  label: 'Rating',
                  value: '${s.rating} (${s.reviews}+)',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.verified_user_rounded,
                  label: 'Warranty',
                  value: '30 Days Assured',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2 of 2x2 Feature Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.schedule_rounded,
                  label: 'Duration',
                  value: '45 – 90 mins',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.currency_rupee_rounded,
                  label: 'Pricing',
                  value: '₹${s.price} Fixed',
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Primary CTA Button: Book Service Now
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => _bookService(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kBrandBlue,
                elevation: 0,
                shadowColor: _kBrandBlue.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Book Service Now',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 16,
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
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _kBadgeBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 19,
              color: _kBrandBlue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11.5,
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
                    fontSize: 13,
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

  // ── 4. What's Included Section ─────────────────────────────────────────────

  Widget _buildWhatsIncludedSection(ServiceItemModel s) {
    final List<_CheckItem> items = [
      const _CheckItem(
        title: 'Full home wiring safety inspection & load test',
        subtitle:
            'Diagnostics of voltage drops, earthing status, and leakage detection.',
      ),
      const _CheckItem(
        title: 'Concealed / casing wiring repair & short-circuit fix',
        subtitle:
            'Precision fault tracing without unneeded wall breaking.',
      ),
      const _CheckItem(
        title: 'High-grade copper conduit replacement',
        subtitle:
            'Flame-retardant (FR/FRLS) certified copper cables only.',
      ),
      const _CheckItem(
        title: 'Distribution board MCB circuit testing & calibration',
        subtitle:
            'Trip curve verification and overload balance check.',
      ),
      const _CheckItem(
        title: 'Post-service cleanup & digital audit report',
        subtitle:
            'App-logged signed safety certification and warranty stamp.',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "What's Included",
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _kTextDark,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'ISI Standard',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _kBrandBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // List Container
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == items.length - 1 ? 0 : 16,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Circular Check Icon Badge
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: _kBadgeBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: _kBrandBlue,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Text Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F2937),
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.subtitle,
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                                color: _kTextMuted,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── 5. Service & Safety Commitment Section ─────────────────────────────────

  Widget _buildSafetyCommitmentSection() {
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
          // Section Title
          const Row(
            children: [
              Icon(
                Icons.verified_rounded,
                size: 19,
                color: _kBrandBlue,
              ),
              SizedBox(width: 8),
              Text(
                'Service & Safety Commitment',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3 Feature Cards
          Row(
            children: [
              Expanded(
                child: _buildCommitmentCard(
                  icon: Icons.local_police_outlined,
                  iconColor: const Color(0xFF059669),
                  title: 'Police\nVerified',
                  subtitle: '100%\nbackground checked',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCommitmentCard(
                  icon: Icons.shield_outlined,
                  iconColor: _kBrandBlue,
                  title: '30-Day\nGuarantee',
                  subtitle: 'Free rework\nif not satisfied',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCommitmentCard(
                  icon: Icons.receipt_long_outlined,
                  iconColor: _kBrandBlue,
                  title: 'Fixed\nPricing',
                  subtitle: 'No surprise\nextra bills',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommitmentCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 26, color: iconColor),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _kTextDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: _kTextMuted,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // ── 6. Nearby Certified Shops & Electricians Section ──────────────────────

  Widget _buildPopularElectriciansSection() {
    final List<_TechnicianProvider> providers = [
      const _TechnicianProvider(
        name: 'Rajesh Kumar',
        company: 'Voltaic Electricals & Engineering Hub',
        specialty: 'Lead Diagnostics & Rewiring Specialist',
        rating: 4.9,
        reviews: 482,
        location: 'Ring Road • 1.8 km (6 min drive)',
        phone: '+91 98250 14820',
        isAvailable: true,
        statusText: 'Available Now',
        avatarUrl:
            'https://images.unsplash.com/photo-1544717305-2782549b5136?w=300&auto=format&fit=crop',
        shopCoverUrl:
            'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&auto=format&fit=crop',
        fullAddress: 'Shop 12–14, Shivalik Complex, Ring Road, Surat',
        staffCount: 6,
      ),
      const _TechnicianProvider(
        name: 'R. Sharma',
        company: 'Apex Power Solutions & Electrical Store',
        specialty: 'High Voltage DB & House Rewiring Master',
        rating: 4.8,
        reviews: 310,
        location: 'Udhna Main Rd • 2.4 km (8 min drive)',
        phone: '+91 98982 33411',
        isAvailable: true,
        statusText: 'Available Now',
        avatarUrl:
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300&auto=format&fit=crop',
        shopCoverUrl:
            'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&auto=format&fit=crop',
        fullAddress: 'Plot 45, Udhna Main Road, Near GIDC, Surat',
        staffCount: 5,
      ),
      const _TechnicianProvider(
        name: 'Rahul K.',
        company: 'VoltCraft Electronics & Service Center',
        specialty: 'Inverter Backup, Fans & Short Circuit Emergency',
        rating: 4.7,
        reviews: 215,
        location: 'Majura Gate • 3.1 km (11 min drive)',
        phone: '+91 97241 88523',
        isAvailable: false,
        statusText: 'Busy (in 45m)',
        avatarUrl:
            'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=300&auto=format&fit=crop',
        shopCoverUrl:
            'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?w=800&auto=format&fit=crop',
        fullAddress: 'Shop 4, Ground Floor, Majura Gate Circle, Surat',
        staffCount: 4,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Nearby Shops & Electricians',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _kTextDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Physical workshops and specialists near your location.',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: _kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: _kBadgeBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  '3 Nearby Hubs',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _kBrandBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Provider & Shop Cards
          ...providers.map((p) => _buildProviderCard(p)),
        ],
      ),
    );
  }

  Widget _buildProviderCard(_TechnicianProvider p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _kBorderLight, width: 1),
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
          // ── Top Shop Storefront Thumbnail & Badges ─────────────────────────
          GestureDetector(
            onTap: () => context.push(
              '${Routes.shopProfile}?id=voltaic_electricals&name=${Uri.encodeComponent(p.company)}',
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                  child: AspectRatio(
                    aspectRatio: 2.5,
                    child: Image.network(
                      p.shopCoverUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: _kBadgeBg,
                        child: const Center(
                          child: Icon(Icons.storefront_rounded, size: 36, color: _kBrandBlue),
                        ),
                      ),
                    ),
                  ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.4, 1.0],
                        colors: [
                          Colors.black.withOpacity(0.2),
                          Colors.transparent,
                          Colors.black.withOpacity(0.65),
                        ],
                      ),
                    ),
                  ),
                ),
                // Top-Left Verified Shop & Staff Count Pill
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.storefront_rounded, size: 12, color: _kBrandBlue),
                        const SizedBox(width: 4),
                        Text(
                          'Shop Hub • ${p.staffCount} Staff',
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
                // Top-Right Open Now Pill
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Open Now',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Bottom Overlay: Shop Name
                Positioned(
                  bottom: 8,
                  left: 12,
                  right: 12,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          p.company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Colors.black87, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Lead Provider Info & Physical Address ──────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar with Online indicator
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            p.avatarUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 50,
                              height: 50,
                              color: const Color(0xFFEFF6FF),
                              child: const Icon(Icons.person, color: _kBrandBlue),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: p.isAvailable
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF6366F1),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Lead Tech Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  '${p.name} (Lead Specialist)',
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: _kTextDark,
                                  ),
                                ),
                              ),
                              // Available Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: p.isAvailable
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
                                        color: p.isAvailable
                                            ? const Color(0xFF047857)
                                            : const Color(0xFF6B21A8),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 3.5),
                                    Text(
                                      p.statusText,
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: p.isAvailable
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
                            p.specialty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: _kTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Physical Street Address & Distance
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: _kBrandBlue),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          p.fullAddress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 11,
                            color: _kTextDark,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Google Rating & Distance Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _kBadgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                          const SizedBox(width: 3),
                          Text(
                            '${p.rating} (${p.reviews} reviews)',
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _kBrandBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.near_me_outlined, size: 13, color: _kBrandBlue),
                          const SizedBox(width: 3),
                          Text(
                            p.location,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Action Buttons: View Shop (Carousel & Details), Call Desk, Request Service
                Row(
                  children: [
                    // View Shop Profile Button
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push(
                          '${Routes.shopProfile}?id=voltaic_electricals&name=${Uri.encodeComponent(p.company)}',
                        ),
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
                              Icon(Icons.storefront_outlined, size: 14, color: _kTextDark),
                              SizedBox(width: 5),
                              Text(
                                'View Shop',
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

                    const SizedBox(width: 8),

                    // Call Icon Button
                    GestureDetector(
                      onTap: () => _showCallSheet(p),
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

                    // Request Service Button
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _bookService(p.name),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _kBrandBlue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Request Service',
                            style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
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
      ),
    );
  }
}

// ── Models for Section Data ──────────────────────────────────────────────────

class _CheckItem {
  final String title;
  final String subtitle;

  const _CheckItem({
    required this.title,
    required this.subtitle,
  });
}

class _TechnicianProvider {
  final String name;
  final String company;
  final String specialty;
  final double rating;
  final int reviews;
  final String location;
  final String phone;
  final bool isAvailable;
  final String statusText;
  final String avatarUrl;
  final String shopCoverUrl;
  final String fullAddress;
  final int staffCount;

  const _TechnicianProvider({
    required this.name,
    required this.company,
    required this.specialty,
    required this.rating,
    required this.reviews,
    required this.location,
    required this.phone,
    required this.isAvailable,
    required this.statusText,
    required this.avatarUrl,
    required this.shopCoverUrl,
    required this.fullAddress,
    this.staffCount = 6,
  });
}

