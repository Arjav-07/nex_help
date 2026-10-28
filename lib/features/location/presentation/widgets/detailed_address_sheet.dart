import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:consumer_app/features/location/models/location_model.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';

/// Zomato / Swiggy / Blinkit style Detailed Address Form Sheet.
class DetailedAddressSheet extends ConsumerStatefulWidget {
  const DetailedAddressSheet({
    super.key,
    required this.pinnedLocation,
  });

  final LocationModel pinnedLocation;

  static Future<LocationModel?> show(
    BuildContext context, {
    required LocationModel pinnedLocation,
  }) {
    return showModalBottomSheet<LocationModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DetailedAddressSheet(pinnedLocation: pinnedLocation),
    );
  }

  @override
  ConsumerState<DetailedAddressSheet> createState() =>
      _DetailedAddressSheetState();
}

class _DetailedAddressSheetState extends ConsumerState<DetailedAddressSheet> {
  final TextEditingController _flatNoCtrl = TextEditingController();
  late final TextEditingController _areaCtrl;
  final TextEditingController _landmarkCtrl = TextEditingController();
  final TextEditingController _otherLabelCtrl = TextEditingController();
  final TextEditingController _receiverNameCtrl = TextEditingController();
  final TextEditingController _receiverPhoneCtrl = TextEditingController();

  String _selectedTag = 'Home'; // 'Home', 'Work', 'Friends & Family', 'Other'
  bool _someoneElseReceives = false;
  String? _flatNoError;

  final List<Map<String, dynamic>> _tagOptions = [
    {'label': 'Home', 'icon': Icons.home_rounded},
    {'label': 'Work', 'icon': Icons.work_rounded},
    {'label': 'Friends & Family', 'icon': Icons.people_alt_rounded},
    {'label': 'Other', 'icon': Icons.location_on_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _areaCtrl = TextEditingController(
      text: widget.pinnedLocation.shortName.isNotEmpty
          ? widget.pinnedLocation.shortName
          : widget.pinnedLocation.title,
    );
  }

  @override
  void dispose() {
    _flatNoCtrl.dispose();
    _areaCtrl.dispose();
    _landmarkCtrl.dispose();
    _otherLabelCtrl.dispose();
    _receiverNameCtrl.dispose();
    _receiverPhoneCtrl.dispose();
    super.dispose();
  }

  void _saveAndProceed() {
    final flatNo = _flatNoCtrl.text.trim();
    if (flatNo.isEmpty) {
      setState(() {
        _flatNoError = 'Please enter house / flat / block number';
      });
      HapticFeedback.heavyImpact();
      return;
    }

    HapticFeedback.mediumImpact();

    final area = _areaCtrl.text.trim();
    final landmark = _landmarkCtrl.text.trim();
    final customTag = _selectedTag == 'Other' && _otherLabelCtrl.text.trim().isNotEmpty
        ? _otherLabelCtrl.text.trim()
        : _selectedTag;

    final fullAddress = [
      flatNo,
      if (area.isNotEmpty) area,
      if (landmark.isNotEmpty) 'Near $landmark',
      widget.pinnedLocation.title,
    ].join(', ');

    final detailedLocation = widget.pinnedLocation.copyWith(
      id: 'saved_${DateTime.now().millisecondsSinceEpoch}',
      title: '$customTag - $area',
      shortName: '$flatNo, $area',
      fullAddress: fullAddress,
      tag: customTag,
      houseFlatNo: flatNo,
      apartmentRoad: area,
      landmark: landmark.isNotEmpty ? landmark : null,
      saveAsType: customTag,
      receiverName: _someoneElseReceives && _receiverNameCtrl.text.trim().isNotEmpty
          ? _receiverNameCtrl.text.trim()
          : null,
      receiverPhone: _someoneElseReceives && _receiverPhoneCtrl.text.trim().isNotEmpty
          ? _receiverPhoneCtrl.text.trim()
          : null,
      isRecent: true,
    );

    ref.read(selectedLocationProvider.notifier).setLocation(detailedLocation);
    ref.read(savedAddressesProvider.notifier).addAddress(detailedLocation);
    ref.read(recentLocationsProvider.notifier).addLocation(detailedLocation);

    Navigator.of(context).pop(detailedLocation);
  }

  @override
  Widget build(BuildContext context) {
    final keyboardPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 10,
        bottom: MediaQuery.paddingOf(context).bottom + 16 + keyboardPadding,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag Handle ──────────────────────────────────────────────
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Header Title & Close ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Enter complete address',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Save address for faster booking & delivery',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Scrollable Form ──────────────────────────────────────────
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Pinned Location Summary Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEFF6FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on,
                            size: 20,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.pinnedLocation.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.pinnedLocation.fullAddress,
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
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF2563EB),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'CHANGE',
                            style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2. House / Flat / Block No.
                  _buildSectionHeader('HOUSE / FLAT / BLOCK NO. *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _flatNoCtrl,
                    onChanged: (_) {
                      if (_flatNoError != null) {
                        setState(() => _flatNoError = null);
                      }
                    },
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Flat 402, 4th Floor, B-Wing',
                      hintStyle: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        color: Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w400,
                      ),
                      errorText: _flatNoError,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: Color(0xFF2563EB),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Apartment / Road / Area
                  _buildSectionHeader('APARTMENT / ROAD / AREA *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _areaCtrl,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Bhavani Heights, Muktanand Nagar Rd',
                      hintStyle: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        color: Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w400,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: Color(0xFF2563EB),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Nearby Landmark
                  _buildSectionHeader('NEARBY LANDMARK (OPTIONAL)'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _landmarkCtrl,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Near Balaji Restaurant / Opp. Deepa Complex',
                      hintStyle: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        color: Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w400,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: Color(0xFF2563EB),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 5. Save Address As (Home, Work, Friends, Other)
                  _buildSectionHeader('SAVE ADDRESS AS'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _tagOptions.map((opt) {
                      final label = opt['label'] as String;
                      final icon = opt['icon'] as IconData;
                      final isSelected = _selectedTag == label;

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedTag = label);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                icon,
                                size: 16,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF4B5563),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                label,
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF374151),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // If Other: Custom Name Field
                  if (_selectedTag == 'Other') ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _otherLabelCtrl,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: "e.g. Gym, Parents' House, Studio",
                        hintStyle: const TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // 6. Receiver Details Toggle (Zomato / Blinkit feature)
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _someoneElseReceives,
                              activeColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: (val) {
                                setState(() {
                                  _someoneElseReceives = val ?? false;
                                });
                              },
                            ),
                            const Expanded(
                              child: Text(
                                'Someone else will receive service/order',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_someoneElseReceives) ...[
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFFE5E7EB),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _receiverNameCtrl,
                            style: const TextStyle(fontFamily: 'SFPro', fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Receiver Name',
                              prefixIcon: const Icon(Icons.person_outline, size: 18),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _receiverPhoneCtrl,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(fontFamily: 'SFPro', fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Receiver Phone Number',
                              prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 7. Save and Proceed Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _saveAndProceed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Save Address & Proceed',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'SFPro',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: Color(0xFF6B7280),
      ),
    );
  }
}
