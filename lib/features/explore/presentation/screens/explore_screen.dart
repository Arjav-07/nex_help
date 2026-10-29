import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';
import 'package:consumer_app/features/location/models/location_model.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';
import 'package:consumer_app/features/location/presentation/widgets/choose_location_sheet.dart';
import '../../models/service_models.dart';
import '../../data/services_catalog.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final AnimationController _searchAnimCtrl;
  late final Animation<double> _searchAnimation;
  String _searchQuery = '';
  // Default selected category matches user screenshot (Electricity / Electrician)
  String _selectedCategoryKey = 'electricity';
  String _selectedCategoryId = 'electrician';
  final Set<String> _bookmarkedIds = {'switch_socket', 'fan_repair'};

  static const _categoryRow1 = [
    _ExploreCategoryItem(
      key: 'home',
      title: 'Home\nServices',
      imagePath: 'assets/icons/service/home.png',
      categoryId: 'electrician',
    ),
    _ExploreCategoryItem(
      key: 'repair',
      title: 'Repair &\nMaint.',
      imagePath: 'assets/icons/service/technichian.png',
      categoryId: 'appliance',
    ),
    _ExploreCategoryItem(
      key: 'beauty',
      title: 'Beauty',
      imagePath: 'assets/icons/service/beauty.png',
      categoryId: 'more',
    ),
    _ExploreCategoryItem(
      key: 'transport',
      title: 'Transport',
      imagePath: 'assets/icons/service/transport.png',
      categoryId: 'vehicle',
    ),
  ];

  static const _categoryRow2 = [
    _ExploreCategoryItem(
      key: 'cleaning',
      title: 'Cleaning',
      imagePath: 'assets/icons/service/cleaning.png',
      categoryId: 'cleaning',
    ),
    _ExploreCategoryItem(
      key: 'plumbing',
      title: 'Plumbing',
      imagePath: 'assets/icons/service/plumbing.png',
      categoryId: 'plumbing',
    ),
    _ExploreCategoryItem(
      key: 'electricity',
      title: 'Electricity',
      imagePath: 'assets/icons/service/electricity.png',
      categoryId: 'electrician',
    ),
    _ExploreCategoryItem(
      key: 'more',
      title: 'More',
      imagePath: 'assets/icons/service/more.png',
      categoryId: null,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 280),
    );
    _searchAnimation = CurvedAnimation(
      parent: _searchAnimCtrl,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.trim().toLowerCase();
      });
    });

    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus) {
        if (!_searchAnimCtrl.isCompleted) {
          _searchAnimCtrl.forward();
        }
      } else if (_searchCtrl.text.isEmpty) {
        if (!_searchAnimCtrl.isDismissed) {
          _searchAnimCtrl.reverse();
        }
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    _searchAnimCtrl.dispose();
    super.dispose();
  }

  void _cancelSearch() {
    HapticFeedback.lightImpact();
    _searchCtrl.clear();
    _searchFocusNode.unfocus();
    _searchAnimCtrl.reverse();
  }

  void _toggleBookmark(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_bookmarkedIds.contains(id)) {
        _bookmarkedIds.remove(id);
      } else {
        _bookmarkedIds.add(id);
      }
    });
  }

  void _navigateToAllServices({String? categoryId}) {
    HapticFeedback.mediumImpact();
    if (categoryId != null && categoryId != 'more') {
      context.push('${Routes.allServices}?category=$categoryId');
    } else {
      context.push(Routes.allServices);
    }
  }

  void _openBookingSheet(ServiceItemModel service) {
    HapticFeedback.mediumImpact();
    final location = ref.read(selectedLocationProvider);
    String selectedSlot = 'Today (30 mins)';

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.paddingOf(ctx).bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Service Image & Title
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      service.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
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
                              '${service.rating} (${service.reviews} reviews)',
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ]
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${service.price}',
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0256F7),
                        ),
                      ),
                      Text(
                        '₹${service.originalPrice}',
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 14),

              // Delivery Address Card
              const Text(
                'Service Address',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F2EC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Color(0xFF0256F7),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.title,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                          Text(
                            location.fullAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        ChooseLocationSheet.show(context);
                      },
                      child: const Text(
                        'Change',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0256F7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Time Slot Selector
              const Text(
                'Select Arrival Slot',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildSlotPill(
                    'Today (30 mins)',
                    selectedSlot == 'Today (30 mins)',
                    () => setSheetState(() => selectedSlot = 'Today (30 mins)'),
                  ),
                  const SizedBox(width: 8),
                  _buildSlotPill(
                    'Tomorrow Morning',
                    selectedSlot == 'Tomorrow Morning',
                    () => setSheetState(
                        () => selectedSlot = 'Tomorrow Morning'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Instant Booking Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: Color(0xFF10B981), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Booked ${service.title} successfully! Pro dispatched.',
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: const Color(0xFF111827),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0256F7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Confirm Booking • ₹${service.price}',
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(
                      '${Routes.bookService}?id=${service.id}&title=${Uri.encodeComponent(service.title)}&category=${Uri.encodeComponent(service.categoryName)}&price=${service.price}',
                    );
                  },
                  icon: const Icon(Icons.assignment_outlined, size: 16),
                  label: const Text(
                    'Add Issue Details & Photos (Step 1 of 2)',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0256F7),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlotPill(String title, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF5F2EC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF0256F7)
                  : const Color(0xFFE5E7EB),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? const Color(0xFF0256F7)
                  : const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationPill(LocationModel location) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ChooseLocationSheet.show(context);
      },
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  'assets/icons/locpin.png',
                  width: 14,
                  height: 14,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.location_on,
                    size: 14,
                    color: Color(0xFF0256F7),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 85),
              child: Text(
                location.shortName.isNotEmpty
                    ? location.shortName
                    : location.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Color(0xFF6B7280),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(double t) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color.lerp(
            const Color(0xFFE5E7EB),
            const Color(0xFF0256F7),
            t,
          )!,
          width: 1.0 + (t * 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: Color.lerp(
              Colors.black.withOpacity(0.03),
              const Color(0xFF0256F7).withOpacity(0.08),
              t,
            )!,
            blurRadius: 6 + (t * 4),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _searchFocusNode.requestFocus();
              if (!_searchAnimCtrl.isCompleted) {
                _searchAnimCtrl.forward();
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 12),
                Icon(
                  Icons.search,
                  color: Color.lerp(
                    const Color(0xFF6B7280),
                    const Color(0xFF0256F7),
                    t,
                  ),
                  size: 20,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              focusNode: _searchFocusNode,
              onTap: () {
                if (!_searchAnimCtrl.isCompleted) {
                  _searchAnimCtrl.forward();
                }
              },
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827),
              ),
              decoration: const InputDecoration(
                hintText: 'Search services, repairs...',
                hintStyle: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF9CA3AF),
                ),
                filled: false,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                _searchCtrl.clear();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.cancel,
                  color: Color(0xFF9CA3AF),
                  size: 16,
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

    // Filter services by category and search query
    final filtered = ServicesCatalog.allServices.where((s) {
      if (_searchQuery.isNotEmpty) {
        return s.title.toLowerCase().contains(_searchQuery) ||
            s.subtitle.toLowerCase().contains(_searchQuery) ||
            s.categoryName.toLowerCase().contains(_searchQuery);
      }
      return s.categoryId == _selectedCategoryId;
    }).toList();

    final selectedCategoryObj = ServicesCatalog.categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
      orElse: () => ServicesCatalog.categories.first,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F2EC),
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              // ── 1. Top Bar: Location Selector Pill & Theme Header ──────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location Bar & Search Bar with automatic extending & stretching out
                      AnimatedBuilder(
                        animation: _searchAnimation,
                        builder: (context, _) {
                          final t = _searchAnimation.value;
                          final isSearchActive = t > 0.001;

                          return Row(
                            children: [
                              // 1. Location Selector Pill (animates, stretches, and slides outside the screen to the left)
                              if (t < 0.999) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: (1.0 - t).clamp(0.0, 1.0),
                                  child: FractionalTranslation(
                                    translation: Offset(-t * 1.8, 0.0),
                                    child: Transform.scale(
                                      scaleX: 1.0 + (t * 0.3),
                                      scaleY: 1.0 - (t * 0.05),
                                      alignment: Alignment.centerLeft,
                                      child: Opacity(
                                        opacity:
                                            (1.0 - (t * 1.15)).clamp(0.0, 1.0),
                                        child:
                                            _buildLocationPill(activeLocation),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: (1.0 - t) * 10.0),
                              ],

                              // 2. Extending Search Bar (Takes remaining/full row width)
                              Expanded(
                                child: _buildSearchBar(t),
                              ),

                              // 3. Cancel Button (fades/slides in on the right when search is active)
                              if (isSearchActive) ...[
                                ClipRect(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: t,
                                    child: Opacity(
                                      opacity: t.clamp(0.0, 1.0),
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 8),
                                        child: GestureDetector(
                                          onTap: _cancelSearch,
                                          behavior: HitTestBehavior.opaque,
                                          child: Container(
                                            height: 48,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6),
                                            alignment: Alignment.center,
                                            child: const Text(
                                              'Cancel',
                                              style: TextStyle(
                                                fontFamily: 'SFPro',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF0256F7),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),

                      // ── 2. Content below Search: Categories or Search Results Header ───
                      if (_searchQuery.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Search Results (${filtered.length})',
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                                letterSpacing: -0.3,
                              ),
                            ),
                            if (filtered.isNotEmpty)
                              Text(
                                'Matches found',
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ] else ...[
                        // ── "Explore Categories" Header with "See All >" Action ───
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Explore Categories',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.3,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _navigateToAllServices(),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'See All',
                                    style: TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 11,
                                    color: Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // ── 2x4 Categories Grid ─
                        _build2x4CategoryGrid(),
                        const SizedBox(height: 22),

                        // ── Dynamic Category Title & Badges ─────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${selectedCategoryObj.name} Services',
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF111827),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                
                              ],
                            ),
                            // Shortcut to View all services in separate screen
                            GestureDetector(
                              onTap: () => _navigateToAllServices(
                                categoryId: _selectedCategoryId,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'All Services ',
                                    style: TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 11,
                                    color: Color(0xFF64748B),
                                  ),
                                ]
                                ),
                              ),
                            
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Trusted Specialists • 4.8+ Rated Pros',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),

              // ── 5. Services 2-Column Grid (Matches Screenshot Exactly) ───────
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No services found for "$_searchQuery"',
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _selectedCategoryId = 'electrician';
                              });
                            },
                            child: const Text(
                              'Reset Filter',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0256F7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filtered[index];
                        return _buildServiceCard(item);
                      },
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── 2x4 Categories Grid Builder ────────────────────────────────────────────

  Widget _build2x4CategoryGrid() {
    return Column(
      children: [
        // Row 1: First 4 categories matching user screenshot
        Row(
          children: _categoryRow1.map((cat) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildCategoryCard(cat),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        // Row 2: Next 4 categories matching user screenshot
        Row(
          children: _categoryRow2.map((cat) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildCategoryCard(cat),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(_ExploreCategoryItem cat) {
    final isSelected = _selectedCategoryKey == cat.key;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        if (cat.categoryId == null || cat.key == 'more' || cat.key == 'beauty') {
          _navigateToAllServices(
            categoryId: cat.categoryId != null && cat.categoryId != 'more'
                ? cat.categoryId
                : null,
          );
        } else {
          setState(() {
            _selectedCategoryKey = cat.key;
            _selectedCategoryId = cat.categoryId!;
          });
        }
      },
      child: Container(
        height: 108,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0256F7)
                : const Color(0xFFF1F5F9),
            width: isSelected ? 1.8 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF0256F7).withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.035),
              blurRadius: isSelected ? 10 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular Icon Badge
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  cat.imagePath,
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.home_repair_service_outlined,
                    size: 22,
                    color: isSelected
                        ? const Color(0xFF0256F7)
                        : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Title Label
            Text(
              cat.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                color: isSelected
                    ? const Color(0xFF0256F7)
                    : const Color(0xFF0F172A),
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Service Card Widget (Matches User Screenshot Exactly) ──────────────────

  Widget _buildServiceCard(ServiceItemModel item) {
    return GestureDetector(
      onTap: () => context.push(Routes.serviceDetail, extra: item),
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(9, 9, 9, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Inset Image with All-Around Rounded Corners & Rating Badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1.20,
                    child: Image.network(
                      item.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFEFF6FF),
                        child: const Center(
                          child: Icon(
                            Icons.handyman_rounded,
                            color: Color(0xFF2526D9),
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Top-Left Rating Badge Pill
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 2.5),
                        Text(
                          '${item.rating}',
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                          ),
                        ),
                        Text(
                          ' (${item.reviews})',
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Title
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
                letterSpacing: -0.3,
              ),
            ),

            const SizedBox(height: 3),

            // Subtitle
            Text(
              item.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w400,
                color: Color(0xFF4B5563),
              ),
            ),

            const Spacer(),

            // Book Button
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => context.push(Routes.serviceDetail, extra: item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 7.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0256F7), // Vibrant Royal Blue matching mockup
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0256F7).withOpacity(0.24),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Book',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 13.5,
                          color: Colors.white,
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
}

class _ExploreCategoryItem {
  const _ExploreCategoryItem({
    required this.key,
    required this.title,
    required this.imagePath,
    required this.categoryId,
  });

  final String key;
  final String title;
  final String imagePath;
  final String? categoryId;
}
