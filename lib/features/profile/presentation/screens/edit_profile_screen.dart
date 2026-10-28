import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:consumer_app/features/profile/providers/profile_provider.dart';

/// Edit Profile / Account Details screen matching user's design (Screen 2).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _flatBuildingCtrl;
  late final TextEditingController _landmarkWingCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pinCtrl;

  late String _selectedGender;
  late bool _oneTapBooking;
  late bool _smsWhatsappAlerts;
  late bool _offersDiscounts;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _nameCtrl = TextEditingController(text: profile.name);
    _emailCtrl = TextEditingController(text: profile.email);
    _phoneCtrl = TextEditingController(
      text: profile.phone.replaceAll('+91 ', '').replaceAll('+91', ''),
    );
    _flatBuildingCtrl = TextEditingController(text: profile.flatBuilding);
    _landmarkWingCtrl = TextEditingController(text: profile.landmarkWing);
    _cityCtrl = TextEditingController(text: profile.city);
    _stateCtrl = TextEditingController(text: profile.state);
    _pinCtrl = TextEditingController(text: profile.pinCode);

    _selectedGender = profile.gender;
    _oneTapBooking = profile.oneTapBooking;
    _smsWhatsappAlerts = profile.smsWhatsappAlerts;
    _offersDiscounts = profile.offersDiscounts;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _flatBuildingCtrl.dispose();
    _landmarkWingCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _useGpsLocation() {
    HapticFeedback.mediumImpact();
    setState(() {
      _flatBuildingCtrl.text = 'Flat 402, Shivalik Heights, VIP Road';
      _landmarkWingCtrl.text = 'Near Reliance Smart Bazaar, Wing B';
      _cityCtrl.text = 'Surat';
      _stateCtrl.text = 'Gujarat';
      _pinCtrl.text = '394210';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Location updated from current GPS',
          style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w600),
        ),
        duration: const Duration(milliseconds: 1600),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFF1E293B),
      ),
    );
  }

  void _changeProfilePhoto() {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF4F46E5)),
                title: const Text('Take New Photo', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _showToast('Camera opened');
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF4F46E5)),
                title: const Text('Choose from Gallery', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _showToast('Photo selected from gallery');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveChanges() {
    HapticFeedback.heavyImpact();
    final current = ref.read(userProfileProvider);
    final updated = current.copyWith(
      name: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : current.name,
      email: _emailCtrl.text.trim().isNotEmpty ? _emailCtrl.text.trim() : current.email,
      phone: '+91 ${_phoneCtrl.text.trim()}',
      gender: _selectedGender,
      flatBuilding: _flatBuildingCtrl.text.trim(),
      landmarkWing: _landmarkWingCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pinCode: _pinCtrl.text.trim(),
      oneTapBooking: _oneTapBooking,
      smsWhatsappAlerts: _smsWhatsappAlerts,
      offersDiscounts: _offersDiscounts,
    );

    ref.read(userProfileProvider.notifier).updateProfile(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF10B981), size: 18),
            SizedBox(width: 8),
            Text(
              'Profile changes saved successfully',
              style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w700),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 2000),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFF1E293B),
      ),
    );

    Navigator.of(context).pop();
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'SFPro')),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Profile Details',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Avatar Section ─────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 2.5,
                          ),
                          image: DecorationImage(
                            image: NetworkImage(profile.avatarUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _changeProfilePhoto,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFF312E81),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Change Profile Photo link
                  GestureDetector(
                    onTap: _changeProfilePhoto,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 15,
                          color: Color(0xFF4F46E5),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Change Profile Photo',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4F46E5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Identity Verified Homeowner badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Color(0xFF059669),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Identity Verified Homeowner',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── 1. Full Name ───────────────────────────────────────────────
            _buildFieldLabel('Full Name *'),
            const SizedBox(height: 6),
            _buildCustomInputBox(
              leading: const Icon(
                Icons.person_outline_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
              controller: _nameCtrl,
            ),
            const SizedBox(height: 4),
            Row(
              children: const [
                Icon(
                  Icons.check_circle_rounded,
                  size: 13,
                  color: Color(0xFF059669),
                ),
                SizedBox(width: 4),
                Text(
                  'Name verified on booking invoice',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF059669),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── 2. Email Address ───────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFieldLabel('Email Address *'),
                _buildStatusPill('✓ Verified', const Color(0xFF059669), const Color(0xFFECFDF5)),
              ],
            ),
            const SizedBox(height: 6),
            _buildCustomInputBox(
              leading: const Icon(
                Icons.mail_outline_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // ── 3. Mobile Number ───────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFieldLabel('Mobile Number *'),
                _buildStatusPill('✓ OTP Linked', const Color(0xFF059669), const Color(0xFFECFDF5)),
              ],
            ),
            const SizedBox(height: 6),
            _buildCustomInputBox(
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('🇮🇳', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 4),
                  Text(
                    '+91',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(width: 8),
                  SizedBox(
                    height: 16,
                    child: VerticalDivider(color: Color(0xFFCBD5E1), width: 1),
                  ),
                  SizedBox(width: 8),
                ],
              ),
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: const [
                EnglishPhoneNumberFormatter(),
              ],
            ),
            const SizedBox(height: 18),

            // ── 4. Gender (Optional) ───────────────────────────────────────
            _buildFieldLabel('Gender (Optional)'),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildGenderPill('Female'),
                const SizedBox(width: 8),
                _buildGenderPill('Male'),
                const SizedBox(width: 8),
                _buildGenderPill('Prefer not to say'),
              ],
            ),
            const SizedBox(height: 24),

            // ── 5. Primary Service Address ─────────────────────────────────
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Color(0xFF4F46E5),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Primary Service Address',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                _buildStatusPill('Default', const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
              ],
            ),
            const SizedBox(height: 2),
            const Text(
              'Technicians are dispatched directly to this pin',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 10),

            // Use Current GPS Location Button
            GestureDetector(
              onTap: _useGpsLocation,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.my_location, size: 16, color: Color(0xFF2563EB)),
                    SizedBox(width: 8),
                    Text(
                      'Use Current GPS Location',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // House / Flat No. & Building *
            _buildFieldLabel('House / Flat No. & Building *'),
            const SizedBox(height: 6),
            _buildCustomInputBox(controller: _flatBuildingCtrl),
            const SizedBox(height: 12),

            // Landmark / Wing Details
            _buildFieldLabel('Landmark / Wing Details'),
            const SizedBox(height: 6),
            _buildCustomInputBox(controller: _landmarkWingCtrl),
            const SizedBox(height: 12),

            // City, State, PIN
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('City *'),
                      const SizedBox(height: 6),
                      _buildCustomInputBox(controller: _cityCtrl),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('State *'),
                      const SizedBox(height: 6),
                      _buildCustomInputBox(controller: _stateCtrl),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('PIN *'),
                      const SizedBox(height: 6),
                      _buildCustomInputBox(
                        controller: _pinCtrl,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Set as 1-Tap Booking Address
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Set as 1-Tap Booking Address',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Auto-fill for electrical, plumbing & deep cleaning',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _oneTapBooking,
                  activeColor: const Color(0xFF4F46E5),
                  onChanged: (val) {
                    setState(() => _oneTapBooking = val);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── 6. Preferences & Notifications ─────────────────────────────
            const Text(
              'Preferences & Notifications',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Stay updated on technician milestones and safety alerts',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  // SMS & WhatsApp Alerts
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: Color(0xFF16A34A),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'SMS & WhatsApp Alerts',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Arrival OTPs & technician live map tracker',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _smsWhatsappAlerts,
                          activeColor: const Color(0xFF4F46E5),
                          onChanged: (val) {
                            setState(() => _smsWhatsappAlerts = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                  // Offers & Festive Discounts
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_offer_outlined,
                            color: Color(0xFF7C3AED),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Offers & Festive Discounts',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Seasonal AC service and festival cleaning vouchers',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _offersDiscounts,
                          activeColor: const Color(0xFF4F46E5),
                          onChanged: (val) {
                            setState(() => _offersDiscounts = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── 7. Save Changes Button ─────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3730A3),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.check, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Save Changes',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Cancel Text Button
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Helper Widgets ─────────────────────────────────────────────────────────

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'SFPro',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1E293B),
      ),
    );
  }

  Widget _buildStatusPill(String text, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'SFPro',
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildCustomInputBox({
    Widget? leading,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: 8),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A),
              ),
              decoration: const InputDecoration(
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
        ],
      ),
    );
  }

  Widget _buildGenderPill(String gender) {
    final isSelected = _selectedGender == gender;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedGender = gender);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3730A3) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            gender,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}
