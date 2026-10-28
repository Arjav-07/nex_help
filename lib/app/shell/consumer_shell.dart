import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../router/routes.dart';

class ConsumerShell extends StatelessWidget {
  const ConsumerShell({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    _NavTab(
      label: 'Home',
      route: Routes.home,
      iconAsset: 'assets/icons/home.png',
      selectedIconAsset: 'assets/icons/home_s.png',
    ),
    _NavTab(
      label: 'Explore',
      route: Routes.explore,
      iconAsset: 'assets/icons/explore.png',
      selectedIconAsset: 'assets/icons/explore_s.png',
    ),
    _NavTab(
      label: 'Bookings',
      route: Routes.bookings,
      iconAsset: 'assets/icons/bookings.png',
      selectedIconAsset: 'assets/icons/booking_s.png',
    ),
    _NavTab(
      label: 'Messages',
      route: Routes.messages,
      iconAsset: 'assets/icons/message.png',
      selectedIconAsset: 'assets/icons/message_s.png',
    ),
    _NavTab(
      label: 'Profile',
      route: Routes.profile,
      iconAsset: 'assets/icons/profile.png',
      selectedIconAsset: 'assets/icons/profile_s.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final idx = _indexFor(location);

    return Scaffold(
      backgroundColor: Color(0xFFF5F2EC),
      body: child,
      bottomNavigationBar: _NexHelpBottomNavBar(
        tabs: _tabs,
        currentIndex: idx,
        onTap: (i) {
          if (idx != i) {
            context.go(_tabs[i].route);
          }
        },
      ),
    );
  }

  int _indexFor(String path) {
    for (var i = 0; i < _tabs.length; i++) {
      if (path.startsWith(_tabs[i].route)) return i;
    }
    return 0;
  }
}

class _NavTab {
  const _NavTab({
    required this.label,
    required this.route,
    required this.iconAsset,
    required this.selectedIconAsset,
  });

  final String label;
  final String route;
  final String iconAsset;
  final String selectedIconAsset;
}

class _NexHelpBottomNavBar extends StatelessWidget {
  const _NexHelpBottomNavBar({
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  final List<_NavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const Color _bgDark = Color(0xFF1C1C1E);
  static const Color _activeBlue = Color(0xFF0256F7);
  static const Color _inactiveGrey = Color(0xFF8E8E93);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = bottomInset > 0 ? bottomInset : 12.0;

    return Container(
      decoration: const BoxDecoration(
        color: _bgDark,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x38000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: 14,
            bottom: bottomPadding,
          ),
          child: Row(
            children: List.generate(tabs.length, (i) {
              final isSelected = currentIndex == i;
              final tab = tabs[i];

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTap(i);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: AnimatedCrossFade(
                          duration: const Duration(milliseconds: 180),
                          crossFadeState: isSelected
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,
                          firstChild: Image.asset(
                            tab.selectedIconAsset,
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                          secondChild: Image.asset(
                            tab.iconAsset,
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        tab.label,
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? _activeBlue : _inactiveGrey,
                          letterSpacing: -0.1,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
