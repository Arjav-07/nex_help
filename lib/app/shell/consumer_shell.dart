import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import '../router/routes.dart';

class ConsumerShell extends StatelessWidget {
  const ConsumerShell({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    _Tab(icon: Icons.home_outlined,       active: Icons.home,          label: 'Home',     route: Routes.home),
    _Tab(icon: Icons.search_outlined,     active: Icons.search,        label: 'Explore',  route: Routes.explore),
    _Tab(icon: Icons.calendar_today_outlined, active: Icons.calendar_today, label: 'Bookings', route: Routes.bookings),
    _Tab(icon: Icons.chat_bubble_outline, active: Icons.chat_bubble,   label: 'Messages', route: Routes.messages),
    _Tab(icon: Icons.person_outline,      active: Icons.person,        label: 'Profile',  route: Routes.profile),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final idx = _indexFor(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        onTap: (i) => context.go(_tabs[i].route),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textTertiary,
        backgroundColor: AppColors.surface,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: AppTextStyles.labelSmall.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.labelSmall,
        items: _tabs.map((t) => BottomNavigationBarItem(
          icon: Icon(t.icon),
          activeIcon: Icon(t.active),
          label: t.label,
        )).toList(),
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

class _Tab {
  const _Tab({
    required this.icon,
    required this.active,
    required this.label,
    required this.route,
  });
  final IconData icon;
  final IconData active;
  final String label;
  final String route;
}
