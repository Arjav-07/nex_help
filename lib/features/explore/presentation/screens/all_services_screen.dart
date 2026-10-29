import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';
import 'package:consumer_app/features/location/presentation/widgets/choose_location_sheet.dart';
import '../../models/service_models.dart';
import '../../data/services_catalog.dart';

class AllServicesScreen extends ConsumerStatefulWidget {
  final String? initialCategoryId;

  const AllServicesScreen({
    super.key,
    this.initialCategoryId,
  });

  @override
  ConsumerState<AllServicesScreen> createState() => _AllServicesScreenState();
}

class _AllServicesScreenState extends ConsumerState<AllServicesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  late String _selectedCategory;
  String _selectedSort = 'recommended';
  String _selectedRating = 'all';
  String _selectedPrice = 'all';
  bool _isExpressOnly = false;
  String _searchQuery = '';
  final Set<String> _bookmarkedIds = {'switch_socket', 'car_wash_wax', 'ac_service'};

  bool get _hasActiveFilters =>
      _selectedCategory != 'all' ||
      _selectedSort != 'recommended' ||
      _selectedRating != 'all' ||
      _selectedPrice != 'all' ||
      _isExpressOnly;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategoryId ?? 'all';
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
                    color: const Color(0xFFE5E7EB),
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
                      ],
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
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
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

  @override
  Widget build(BuildContext context) {
    final activeLocation = ref.watch(selectedLocationProvider);

    // Filter services based on category, search query, and filters
    List<ServiceItemModel> filtered = ServicesCatalog.allServices.where((s) {
      if (_searchQuery.isNotEmpty) {
        final matchesQuery = s.title.toLowerCase().contains(_searchQuery) ||
            s.subtitle.toLowerCase().contains(_searchQuery) ||
            s.categoryName.toLowerCase().contains(_searchQuery);
        if (!matchesQuery) return false;
      }

      if (_selectedCategory != 'all') {
        if (s.categoryId != _selectedCategory) return false;
      }

      // Rating filter
      if (_selectedRating == '4_8') {
        if (s.rating < 4.8) return false;
      } else if (_selectedRating == '4_5') {
        if (s.rating < 4.5) return false;
      }

      // Price filter
      if (_selectedPrice == 'under_299') {
        if (s.price > 299) return false;
      } else if (_selectedPrice == '299_499') {
        if (s.price < 299 || s.price > 499) return false;
      } else if (_selectedPrice == '500_plus') {
        if (s.price < 500) return false;
      }

      // Express 30m filter
      if (_isExpressOnly) {
        final isExpress = s.categoryId == 'electrician' ||
            s.categoryId == 'plumbing' ||
            s.price <= 349;
        if (!isExpress) return false;
      }

      return true;
    }).toList();

    // Sorting
    if (_selectedSort == 'rating_high') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_selectedSort == 'price_low') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (_selectedSort == 'price_high') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F2EC),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F2EC),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Color(0xFF111827),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'All Services',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 1),
              Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.location_on,
                        color: Color(0xFF0256F7),
                        size: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    activeLocation.shortName.isNotEmpty
                        ? activeLocation.shortName
                        : 'Delivering to Surat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── 1. Search Bar ──────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1.0,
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
                      children: [
                        const SizedBox(width: 14),
                        const Icon(
                          Icons.search,
                          color: Color(0xFF6B7280),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827),
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search all 36+ services, repairs, cleaning...',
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
                            onTap: () => _searchCtrl.clear(),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Icon(
                                Icons.cancel,
                                color: Color(0xFF9CA3AF),
                                size: 18,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── 2. Filter Menu Pills Row ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Service / Category Menu Pill
                        _buildServiceMenuPill(),
                        const SizedBox(width: 8),

                        // Sort By Menu Pill
                        _buildSortMenuPill(),
                        const SizedBox(width: 8),

                        // Rating Menu Pill
                        _buildRatingMenuPill(),
                        const SizedBox(width: 8),

                        // Price Menu Pill
                        _buildPriceMenuPill(),
                        const SizedBox(width: 8),

                        // Express 30m Toggle Pill
                        _buildExpressPill(),

                        // Reset Filters Pill
                        if (_hasActiveFilters) ...[
                          const SizedBox(width: 8),
                          _buildResetFiltersPill(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // ── 3. Section Banner ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _selectedCategory == 'all'
                              ? 'All Services (${filtered.length})'
                              : '${_getCategoryName(_selectedCategory)} Services (${filtered.length})',
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.verified_rounded, size: 14, color: Color(0xFF059669)),
                          SizedBox(width: 4),
                          Text(
                            'Certified Pros',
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
                ),
              ),

              // ── 4. Services 2-Column Grid ──────────────────────────────────
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: Color(0xFF9CA3AF),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No services found for "$_searchQuery"'
                                : 'No services match the selected filters',
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _selectedCategory = 'all';
                                _selectedSort = 'recommended';
                                _selectedRating = 'all';
                                _selectedPrice = 'all';
                                _isExpressOnly = false;
                              });
                            },
                            child: const Text(
                              'Show All 36 Services',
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

  String _getCategoryName(String id) {
    if (id == 'all') return 'All Services';
    final cat = ServicesCatalog.categories.firstWhere(
      (c) => c.id == id,
      orElse: () => const CategoryModel(
        id: 'all',
        name: 'All Services',
        shortName: 'All',
        icon: Icons.all_inclusive_rounded,
      ),
    );
    return cat.name;
  }

  IconData _getCategoryIcon(String id) {
    if (id == 'all') return Icons.handyman_rounded;
    final cat = ServicesCatalog.categories.firstWhere(
      (c) => c.id == id,
      orElse: () => const CategoryModel(
        id: 'all',
        name: 'All Services',
        shortName: 'All',
        icon: Icons.all_inclusive_rounded,
      ),
    );
    return cat.icon;
  }

  // ── Service / Category Menu Pill ──────────────────────────────
  Widget _buildServiceMenuPill() {
    final isSelected = _selectedCategory != 'all';
    final categoryName = _selectedCategory == 'all'
        ? 'All Services'
        : _getCategoryName(_selectedCategory);
    final count = _selectedCategory == 'all'
        ? ServicesCatalog.allServices.length
        : ServicesCatalog.allServices
            .where((s) => s.categoryId == _selectedCategory)
            .length;
    final icon = _selectedCategory == 'all'
        ? Icons.tune_rounded
        : _getCategoryIcon(_selectedCategory);

    return PopupMenuButton<String>(
      tooltip: 'Select Service',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
      ),
      onSelected: (val) {
        HapticFeedback.selectionClick();
        setState(() => _selectedCategory = val);
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        _buildServiceMenuItem(
          id: 'all',
          title: 'All Services',
          count: ServicesCatalog.allServices.length,
          icon: Icons.all_inclusive_rounded,
          isSelected: _selectedCategory == 'all',
        ),
        const PopupMenuDivider(height: 1),
        ...ServicesCatalog.categories.where((c) => c.id != 'more').map((cat) {
          final catCount = ServicesCatalog.allServices
              .where((s) => s.categoryId == cat.id)
              .length;
          return _buildServiceMenuItem(
            id: cat.id,
            title: cat.name,
            count: catCount,
            icon: cat.icon,
            isSelected: _selectedCategory == cat.id,
          );
        }),
      ],
      child: _buildPillContainer(
        icon: icon,
        label: isSelected ? '$categoryName ($count)' : 'Service: All ($count)',
        isActive: isSelected,
        hasDropdown: true,
      ),
    );
  }

  PopupMenuItem<String> _buildServiceMenuItem({
    required String id,
    required String title,
    required int count,
    required IconData icon,
    required bool isSelected,
  }) {
    return PopupMenuItem<String>(
      value: id,
      height: 44,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFEFF6FF)
                  : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color: isSelected
                  ? const Color(0xFF0256F7)
                  : const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF0256F7)
                    : const Color(0xFF111827),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF0256F7)
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ),
          if (isSelected) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.check_rounded,
              size: 16,
              color: Color(0xFF0256F7),
            ),
          ],
        ],
      ),
    );
  }

  // ── Sort By Menu Pill ─────────────────────────────────────────
  Widget _buildSortMenuPill() {
    final isSelected = _selectedSort != 'recommended';
    final label = switch (_selectedSort) {
      'rating_high' => 'Rating: High to Low',
      'price_low' => 'Price: Low to High',
      'price_high' => 'Price: High to Low',
      _ => 'Sort By',
    };

    return PopupMenuButton<String>(
      tooltip: 'Sort Options',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
      ),
      onSelected: (val) {
        HapticFeedback.selectionClick();
        setState(() => _selectedSort = val);
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        _buildStandardMenuItem(
          id: 'recommended',
          title: 'Recommended / Popular',
          icon: Icons.recommend_rounded,
          isSelected: _selectedSort == 'recommended',
        ),
        _buildStandardMenuItem(
          id: 'rating_high',
          title: 'Rating: High to Low',
          icon: Icons.star_rounded,
          isSelected: _selectedSort == 'rating_high',
        ),
        _buildStandardMenuItem(
          id: 'price_low',
          title: 'Price: Low to High',
          icon: Icons.arrow_upward_rounded,
          isSelected: _selectedSort == 'price_low',
        ),
        _buildStandardMenuItem(
          id: 'price_high',
          title: 'Price: High to Low',
          icon: Icons.arrow_downward_rounded,
          isSelected: _selectedSort == 'price_high',
        ),
      ],
      child: _buildPillContainer(
        icon: Icons.swap_vert_rounded,
        label: label,
        isActive: isSelected,
        hasDropdown: true,
      ),
    );
  }

  // ── Rating Filter Menu Pill ───────────────────────────────────
  Widget _buildRatingMenuPill() {
    final isSelected = _selectedRating != 'all';
    final label = switch (_selectedRating) {
      '4_8' => 'Top Rated (4.8+ ⭐)',
      '4_5' => '4.5+ ⭐',
      _ => 'Rating',
    };

    return PopupMenuButton<String>(
      tooltip: 'Filter by Rating',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
      ),
      onSelected: (val) {
        HapticFeedback.selectionClick();
        setState(() => _selectedRating = val);
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        _buildStandardMenuItem(
          id: 'all',
          title: 'All Ratings',
          icon: Icons.star_border_rounded,
          isSelected: _selectedRating == 'all',
        ),
        _buildStandardMenuItem(
          id: '4_8',
          title: 'Top Rated ⭐ (4.8 & above)',
          icon: Icons.star_rounded,
          isSelected: _selectedRating == '4_8',
        ),
        _buildStandardMenuItem(
          id: '4_5',
          title: 'Highly Rated (4.5 & above)',
          icon: Icons.star_half_rounded,
          isSelected: _selectedRating == '4_5',
        ),
      ],
      child: _buildPillContainer(
        icon: Icons.star_rounded,
        label: label,
        isActive: isSelected,
        hasDropdown: true,
      ),
    );
  }

  // ── Price Filter Menu Pill ────────────────────────────────────
  Widget _buildPriceMenuPill() {
    final isSelected = _selectedPrice != 'all';
    final label = switch (_selectedPrice) {
      'under_299' => 'Under ₹299',
      '299_499' => '₹299 - ₹499',
      '500_plus' => '₹500 & Above',
      _ => 'Price',
    };

    return PopupMenuButton<String>(
      tooltip: 'Filter by Price',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
      ),
      onSelected: (val) {
        HapticFeedback.selectionClick();
        setState(() => _selectedPrice = val);
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        _buildStandardMenuItem(
          id: 'all',
          title: 'All Prices',
          icon: Icons.payments_outlined,
          isSelected: _selectedPrice == 'all',
        ),
        _buildStandardMenuItem(
          id: 'under_299',
          title: 'Budget: Under ₹299',
          icon: Icons.savings_outlined,
          isSelected: _selectedPrice == 'under_299',
        ),
        _buildStandardMenuItem(
          id: '299_499',
          title: 'Standard: ₹299 - ₹499',
          icon: Icons.sell_outlined,
          isSelected: _selectedPrice == '299_499',
        ),
        _buildStandardMenuItem(
          id: '500_plus',
          title: 'Premium: ₹500 & Above',
          icon: Icons.diamond_outlined,
          isSelected: _selectedPrice == '500_plus',
        ),
      ],
      child: _buildPillContainer(
        icon: Icons.currency_rupee_rounded,
        label: label,
        isActive: isSelected,
        hasDropdown: true,
      ),
    );
  }

  // ── Express 30m Toggle Pill ───────────────────────────────────
  Widget _buildExpressPill() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _isExpressOnly = !_isExpressOnly);
      },
      child: _buildPillContainer(
        icon: Icons.bolt_rounded,
        label: 'Express 30m',
        isActive: _isExpressOnly,
        hasDropdown: false,
      ),
    );
  }

  // ── Reset Filters Pill ────────────────────────────────────────
  Widget _buildResetFiltersPill() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        setState(() {
          _selectedCategory = 'all';
          _selectedSort = 'recommended';
          _selectedRating = 'all';
          _selectedPrice = 'all';
          _isExpressOnly = false;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7.5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFECACA), width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.close_rounded, size: 14, color: Color(0xFFDC2626)),
            SizedBox(width: 4),
            Text(
              'Reset',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildStandardMenuItem({
    required String id,
    required String title,
    required IconData icon,
    required bool isSelected,
  }) {
    return PopupMenuItem<String>(
      value: id,
      height: 44,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFEFF6FF)
                  : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color: isSelected
                  ? const Color(0xFF0256F7)
                  : const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF0256F7)
                    : const Color(0xFF111827),
              ),
            ),
          ),
          if (isSelected)
            const Icon(
              Icons.check_rounded,
              size: 16,
              color: Color(0xFF0256F7),
            ),
        ],
      ),
    );
  }

  Widget _buildPillContainer({
    required IconData icon,
    required String label,
    required bool isActive,
    required bool hasDropdown,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7.5),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF0256F7) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? const Color(0xFF0256F7) : const Color(0xFFE5E7EB),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? const Color(0xFF0256F7).withOpacity(0.20)
                : Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isActive ? Colors.white : const Color(0xFF0256F7),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: isActive ? Colors.white : const Color(0xFF111827),
            ),
          ),
          if (hasDropdown) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: isActive
                  ? Colors.white.withOpacity(0.9)
                  : const Color(0xFF6B7280),
            ),
          ],
        ],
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
