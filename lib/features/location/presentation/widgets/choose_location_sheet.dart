import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:consumer_app/features/location/models/location_model.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';
import 'package:consumer_app/features/location/services/geocoding_service.dart';
import 'package:consumer_app/features/location/presentation/screens/map_picker_screen.dart';

/// Modal bottom sheet matching user's exact saved address cards design.
/// - Stores all previous saved addresses
/// - Allows selecting any previous address
/// - Allows adding a new address via Google Maps pin picker & detailed address form
/// - Covers bottom navbar completely via useRootNavigator: true
class ChooseLocationSheet extends ConsumerStatefulWidget {
  const ChooseLocationSheet({super.key});

  static Future<LocationModel?> show(BuildContext context) {
    return showModalBottomSheet<LocationModel>(
      context: context,
      useRootNavigator: true, // Covers the entire screen including bottom navbar!
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const ChooseLocationSheet(),
    );
  }

  @override
  ConsumerState<ChooseLocationSheet> createState() =>
      _ChooseLocationSheetState();
}

class _ChooseLocationSheetState extends ConsumerState<ChooseLocationSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  List<LocationModel> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() async {
    final query = _searchCtrl.text.trim();
    setState(() => _searchQuery = query);

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    final results = await GeocodingService.search(
      query,
      proximityLat: 21.2425,
      proximityLng: 72.8856,
    );
    if (!mounted) return;
    setState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }

  void _selectLocation(LocationModel location) {
    HapticFeedback.lightImpact();
    ref.read(selectedLocationProvider.notifier).setLocation(location);
    ref.read(recentLocationsProvider.notifier).addLocation(location);
    Navigator.of(context).pop(location);
  }

  void _useCurrentLocation() {
    HapticFeedback.mediumImpact();
    _selectLocation(bhavaniHeightsLocation);
  }

  void _openMapPicker() async {
    HapticFeedback.mediumImpact();
    final navigator = Navigator.of(context, rootNavigator: true);
    final currentLoc = ref.read(selectedLocationProvider);

    // Close bottom sheet first
    Navigator.of(context).pop();

    // Open full-screen Map Picker on rootNavigator (navbar hidden)
    final result = await navigator.push<LocationModel>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MapPickerScreen(initialLocation: currentLoc),
      ),
    );

    if (result != null) {
      // Store newly created address into saved addresses list & active location
      ref.read(selectedLocationProvider.notifier).setLocation(result);
      ref.read(savedAddressesProvider.notifier).addAddress(result);
      ref.read(recentLocationsProvider.notifier).addLocation(result);
    }
  }

  void _showNotice(String message) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'SFPro',
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        duration: const Duration(milliseconds: 1800),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFF1E293B),
      ),
    );
  }

  void _showAddressOptions(LocationModel addr) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.check, color: Color(0xFF0256F7)),
                title: const Text(
                  'Select this address',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _selectLocation(addr);
                },
              ),
              ListTile(
                leading: Image.asset('assets/icons/copy.png', width: 20, height: 20,),
                title: const Text(
                  'Copy full address',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: addr.fullAddress));
                  Navigator.of(ctx).pop();
                  _showNotice('Address copied to clipboard');
                },
              ),
              ListTile(
                leading: Image.asset('assets/icons/delete.png', width: 20, height: 20,),
                title: const Text(
                  'Delete address',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDC2626),
                  ),
                ),
                onTap: () {
                  ref.read(savedAddressesProvider.notifier).removeAddress(addr.id);
                  Navigator.of(ctx).pop();
                  _showNotice('Address deleted');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedAddresses = ref.watch(savedAddressesProvider);
    final activeLocation = ref.watch(selectedLocationProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.90;

    return Container(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F2EC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag Handle ──────────────────────────────────────────────
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Header: Title & Close Button ─────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select delivery location',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.3,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Search Bar Pill ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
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
                    color: Color(0xFF334155),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1E293B),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search for area, street name...',
                        hintStyle: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF94A3B8),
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
                          color: Color(0xFF94A3B8),
                          size: 18,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ── Scrollable Body ──────────────────────────────────────────
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: MediaQuery.paddingOf(context).bottom + 20,
              ),
              children: [
                // If user is searching, show live filtered results
                if (_searchQuery.isNotEmpty) ...[
                  if (_isSearching)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF0256F7),
                          ),
                        ),
                      ),
                    )
                  else if (_searchResults.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: Text(
                          'No locations found. Try another search.',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    )
                  else
                    ..._searchResults.map((loc) => _buildSearchResultTile(loc)),
                ] else ...[
                  // ── Top Action Container (Use Current Location & Add New Address) ──
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // 1. Use your current location
                        _buildActionRow(
                          icon: Image.asset(
                            'assets/icons/locpin.png',
                            width: 20,
                            height: 20,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.my_location,
                              color: Color(0xFF0256F7),
                              size: 22,
                            ),
                          ),
                          title: 'Use your current location',
                          subtitle: 'Bhavani Heights',
                          onTap: _useCurrentLocation,
                        ),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF1F5F9),
                        ),

                        // 2. Add new address -> Opens Google Maps Picker!
                        _buildActionRow(
                          icon: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0256F7).withOpacity(0.10),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.add,
                                color: Color(0xFF0256F7),
                                size: 18,
                              ),
                            ),
                          ),
                          title: 'Add new address',
                          subtitle: 'Pin on Google Map & enter full address',
                          onTap: _openMapPicker,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Your Saved Addresses Header ──────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your saved addresses',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        '${savedAddresses.length} saved',
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ── Saved Address Cards (Matches Previous One Exactly!) ───
                  ...savedAddresses.map((addr) {
                    final isSelected = addr.id == activeLocation.id;
                    return _buildSavedAddressCard(
                      addr,
                      isSelected: isSelected,
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Action Row Helper ──────────────────────────────────────────────────────

  Widget _buildActionRow({
    required Widget icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32,
              alignment: Alignment.centerLeft,
              child: icon,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0256F7),
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  // ── Saved Address Card Helper (Exact Look from User's Screenshot!) ──────────

  Widget _buildSavedAddressCard(LocationModel addr, {required bool isSelected}) {
    final isHome = addr.saveAsType == 'Home' || addr.title.toLowerCase() == 'home';
    final phone = addr.receiverPhone ?? '9723426161';
    final String imageAsset = isHome
        ? 'assets/icons/lochome.png'
        : 'assets/icons/locpin.png';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? const Color(0xFF0256F7).withOpacity(0.5
          ) : const Color(0xFFE2E8F0),
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _selectLocation(addr),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left icon badge: Image container with lochome.png / locpin.png
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isHome
                      ? const Color(0xFF0256F7).withOpacity(0.10)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Image.asset(
                    imageAsset,
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      isHome ? Icons.home_rounded : Icons.location_on_rounded,
                      color: const Color(0xFF0256F7),
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Middle Column with Address details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Active Pill / Thumbtack icon
                    Row(
                      children: [
                        Text(
                          addr.title,
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0256F7).withOpacity(0.10),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0256F7),
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Image.asset(
                          isSelected
                              ? 'assets/icons/selected_pin.png'
                              : 'assets/icons/unselected_pin.png',
                          width: 14,
                          height: 14,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            isSelected
                                ? Icons.push_pin
                                : Icons.push_pin_outlined,
                            size: 18,
                            color: isSelected
                                ? const Color(0xFF0256F7)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Full address text
                    Text(
                      addr.fullAddress,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Phone number
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                        children: [
                          const TextSpan(text: 'Phone number: '),
                          TextSpan(
                            text: phone,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Bottom action buttons: More (...) and Share
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _showAddressOptions(addr),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.more_horiz,
                              size: 16,
                              color: Color(0xFF0256F7),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: addr.fullAddress));
                            _showNotice('Address copied to clipboard');
                          },
                          child: Container(
                          ),
                        ),
                      ],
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

  // ── Search Result Tile ─────────────────────────────────────────────────────

  Widget _buildSearchResultTile(LocationModel loc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: () => _selectLocation(loc),
        leading: Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFEFF6FF),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset(
              'assets/icons/locpin.png',
              width: 22,
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.location_on,
                size: 20,
                color: Color(0xFF0256F7),
              ),
            ),
          ),
        ),
        title: Text(
          loc.title,
          style: const TextStyle(
            fontFamily: 'SFPro',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF1E293B),
          ),
        ),
        subtitle: Text(
          loc.fullAddress,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'SFPro',
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
