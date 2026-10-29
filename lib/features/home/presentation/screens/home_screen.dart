import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import 'package:consumer_app/features/location/models/location_model.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';
import 'package:consumer_app/features/location/presentation/widgets/choose_location_sheet.dart';
import 'package:consumer_app/features/notifications/providers/notifications_provider.dart';

/// Consumer Home Screen — matches Figma `home-screen-default` design.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    return Scaffold(
      backgroundColor: Color(0xFFF5F2EC),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 1. Top Profile Header & Notifications ────────────────────
              const _TopHeader(),

              const SizedBox(height: 18),

              // ── 2. Location Selector Pill ────────────────────────────────
              const _LocationPill(),

              const SizedBox(height: 18),

              // ── 3. Premium Providers Hero Banner ─────────────────────────
              const _PremiumBanner(),

              const SizedBox(height: 24),

              // ── 5. Explore Categories ────────────────────────────────────
              const _CategoriesSection(),

              const SizedBox(height: 24),

              // ── 6. Nearby Providers ──────────────────────────────────────
              const _NearbyProvidersSection(),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 1. Top Header ─────────────────────────────────────────────────────────────

class _TopHeader extends ConsumerWidget {
  const _TopHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // User Avatar & Greeting
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&auto=format&fit=crop',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Hello,',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Arjun',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Notification Bell Icon with Badge
        GestureDetector(
          onTap: () => context.push(Routes.notifications),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/icons/notification.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.notifications_none_rounded,
                    size: 18,
                    color: Color(0xFF111827),
                  ),
                ),
                // Blue badge indicator when unread notifications exist
                if (unreadCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0256F7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── 2. Location Selector Pill ─────────────────────────────────────────────────

class _LocationPill extends ConsumerWidget {
  const _LocationPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(selectedLocationProvider);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ChooseLocationSheet.show(context);
      },
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Location Pin Badge with custom image
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  'assets/icons/locpin.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.location_on,
                    size: 19,
                    color: Color(0xFF0256F7),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Location details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    (location.tag ?? 'YOUR LOCATION').toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: Color(0xFF0256F7),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    location.shortName.isNotEmpty
                        ? location.shortName
                        : location.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
            ),

            // Dropdown Arrow
            const Icon(
              Icons.keyboard_arrow_down,
              size: 20,
              color: Color(0xFF6B7280),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 3. Premium Providers Hero Banner ──────────────────────────────────────────

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF020617),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag: TOP EXPERTS, JUST FOR YOU!
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            
            child: const Text(
              'TOP EXPERTS, JUST FOR YOU!',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF3882FF),
                letterSpacing: 0.4,
              ),
            ),
          ),

          const SizedBox(height: 4),

          // Big Headline
          const Text(
            'Premium Providers',
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 6),

          // Subtitle
          Text(
            'Verified professionals with fast-in-service, faster response and trusted ratings.',
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.72),
              height: 1.35,
            ),
          ),

          const SizedBox(height: 16),

          // Bottom Row: Overlapping Avatars + "Explore →"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Overlapping provider avatars
              SizedBox(
                height: 30,
                width: 80,
                child: Stack(
                  children: const [
                    Positioned(
                      left: 0,
                      child: _AvatarCircle(
                        imageUrl:
                            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&auto=format&fit=crop',
                      ),
                    ),
                    Positioned(
                      left: 18,
                      child: _AvatarCircle(
                        imageUrl:
                            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100&auto=format&fit=crop',
                      ),
                    ),
                    Positioned(
                      left: 36,
                      child: _AvatarCircle(
                        imageUrl:
                            'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=100&auto=format&fit=crop',
                      ),
                    ),
                  ],
                ),
              ),

              // Explore Button
              GestureDetector(
                onTap: () => context.push(Routes.explore),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Explore',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3882FF),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: Color(0xFF3882FF),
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
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.imageUrl});
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF0F172A), width: 2),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// ── 5. Explore Categories ─────────────────────────────────────────────────────

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  static const _row1 = [
    _CategoryItem(
      title: 'Home\nServices',
      imagePath: 'assets/icons/service/home.png',
      categoryId: 'electrician',
    ),
    _CategoryItem(
      title: 'Repair &\nMaint.',
      imagePath: 'assets/icons/service/technichian.png',
      categoryId: 'appliance',
    ),
    _CategoryItem(
      title: 'Beauty',
      imagePath: 'assets/icons/service/beauty.png',
      categoryId: 'more',
    ),
    _CategoryItem(
      title: 'Transport',
      imagePath: 'assets/icons/service/transport.png',
      categoryId: 'vehicle',
    ),
  ];

  static const _row2 = [
    _CategoryItem(
      title: 'Cleaning',
      imagePath: 'assets/icons/service/cleaning.png',
      categoryId: 'cleaning',
    ),
    _CategoryItem(
      title: 'Plumbing',
      imagePath: 'assets/icons/service/plumbing.png',
      categoryId: 'plumbing',
    ),
    _CategoryItem(
      title: 'Electricity',
      imagePath: 'assets/icons/service/electricity.png',
      categoryId: 'electrician',
    ),
    _CategoryItem(
      title: 'More',
      imagePath: 'assets/icons/service/more.png',
      categoryId: null,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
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
              onTap: () => context.push(Routes.allServices),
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

        const SizedBox(height: 14),

        // 4 Category Items per Row — Row 1
        Row(
          children: _row1.map((cat) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _CategoryCard(item: cat),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        // 4 Category Items per Row — Row 2
        Row(
          children: _row2.map((cat) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _CategoryCard(item: cat),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _CategoryItem {
  const _CategoryItem({
    required this.title,
    required this.imagePath,
    this.categoryId,
  });

  final String title;
  final String imagePath;
  final String? categoryId;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.item});
  final _CategoryItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (item.categoryId != null) {
          context.push('${Routes.allServices}?category=${item.categoryId}');
        } else {
          context.push(Routes.allServices);
        }
      },
      child: Container(
        height: 106,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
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
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  item.imagePath,
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.home_repair_service_outlined,
                    size: 20,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Title label
            Text(
              item.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 6. Nearby Providers ───────────────────────────────────────────────────────

class _NearbyProvidersSection extends ConsumerWidget {
  const _NearbyProvidersSection();

  static const _providers = [
    _ProviderData(
      name: 'Sharma Electricals',
      category: 'Electrical & AC Maintenance',
      rating: 4.8,
      reviewsCount: 210,
      distance: '1.2 km away',
      imageUrl:
          'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=500&auto=format&fit=crop',
    ),
    _ProviderData(
      name: 'Glow Beauty Studio',
      category: 'Bridal Makeup & Skin Care',
      rating: 4.9,
      reviewsCount: 175,
      distance: '0.8 km away',
      imageUrl:
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=500&auto=format&fit=crop',
    ),
    _ProviderData(
      name: 'QuickFix Plumbing',
      category: 'Plumbing & Pipe Repair',
      rating: 4.7,
      reviewsCount: 94,
      distance: '1.5 km away',
      imageUrl:
          'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=500&auto=format&fit=crop',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(selectedLocationProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nearby Providers',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Near ${location.title}',
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => context.push(Routes.explore),
              child: const Row(
                children: [
                  Text(
                    'View All',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6B7280),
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

        const SizedBox(height: 14),

        // Horizontal Card Carousel
        SizedBox(
          height: 216,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _providers.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return _ProviderCard(data: _providers[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _ProviderData {
  const _ProviderData({
    required this.name,
    required this.category,
    required this.rating,
    required this.reviewsCount,
    required this.distance,
    required this.imageUrl,
  });

  final String name;
  final String category;
  final double rating;
  final int reviewsCount;
  final String distance;
  final String imageUrl;
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({required this.data});
  final _ProviderData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with Badges
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(19)),
                child: Image.network(
                  data.imageUrl,
                  height: 115,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 115,
                    color: const Color(0xFFF3F4F6),
                    child: const Icon(Icons.business, color: Color(0xFF9CA3AF)),
                  ),
                ),
              ),

              // "TOP RATED" Blue Badge
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0256F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.verified,
                        size: 11,
                        color: Colors.white,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'TOP RATED',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Favorite Heart Icon
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.favorite_border,
                      size: 16,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Provider Information
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 8),

                // Rating & Distance Row
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${data.rating}',
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      ' (${data.reviewsCount})',
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      data.distance,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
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
