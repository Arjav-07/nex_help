import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.kycTier,
    required this.avatarUrl,
    required this.gender,
    required this.flatBuilding,
    required this.landmarkWing,
    required this.city,
    required this.state,
    required this.pinCode,
    this.oneTapBooking = true,
    this.language = 'English (India)',
    this.pushNotifications = true,
    this.smsWhatsappAlerts = true,
    this.offersDiscounts = true,
  });

  final String name;
  final String phone;
  final String email;
  final String kycTier;
  final String avatarUrl;
  final String gender; // 'Female', 'Male', 'Prefer not to say'
  final String flatBuilding;
  final String landmarkWing;
  final String city;
  final String state;
  final String pinCode;
  final bool oneTapBooking;
  final String language;
  final bool pushNotifications;
  final bool smsWhatsappAlerts;
  final bool offersDiscounts;

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? kycTier,
    String? avatarUrl,
    String? gender,
    String? flatBuilding,
    String? landmarkWing,
    String? city,
    String? state,
    String? pinCode,
    bool? oneTapBooking,
    String? language,
    bool? pushNotifications,
    bool? smsWhatsappAlerts,
    bool? offersDiscounts,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      kycTier: kycTier ?? this.kycTier,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      flatBuilding: flatBuilding ?? this.flatBuilding,
      landmarkWing: landmarkWing ?? this.landmarkWing,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      oneTapBooking: oneTapBooking ?? this.oneTapBooking,
      language: language ?? this.language,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      smsWhatsappAlerts: smsWhatsappAlerts ?? this.smsWhatsappAlerts,
      offersDiscounts: offersDiscounts ?? this.offersDiscounts,
    );
  }
}

class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier()
      : super(
          const UserProfile(
            name: 'Pooja Sharma',
            phone: '+91 98250 14820',
            email: 'pooja.sharma@example.com',
            kycTier: 'Tier 1 KYC Verified',
            avatarUrl:
                'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&auto=format&fit=crop',
            gender: 'Female',
            flatBuilding: 'Flat 402, Shivalik Heights, VIP Road',
            landmarkWing: 'Near Reliance Smart Bazaar, Wing B',
            city: 'Surat',
            state: 'Gujarat',
            pinCode: '394210',
            oneTapBooking: true,
            language: 'English (India)',
            pushNotifications: true,
            smsWhatsappAlerts: true,
            offersDiscounts: true,
          ),
        );

  void updateProfile(UserProfile updated) {
    state = updated;
  }

  void togglePushNotifications(bool val) {
    state = state.copyWith(pushNotifications: val);
  }

  void toggleSmsWhatsapp(bool val) {
    state = state.copyWith(smsWhatsappAlerts: val);
  }

  void toggleOffers(bool val) {
    state = state.copyWith(offersDiscounts: val);
  }

  void toggleOneTapBooking(bool val) {
    state = state.copyWith(oneTapBooking: val);
  }

  void setLanguage(String lang) {
    state = state.copyWith(language: lang);
  }

  void setGender(String gender) {
    state = state.copyWith(gender: gender);
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  return UserProfileNotifier();
});
