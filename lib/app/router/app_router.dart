import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'routes.dart';
import '../shell/consumer_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/explore/presentation/screens/explore_screen.dart';
import '../../features/explore/presentation/screens/all_services_screen.dart';
import '../../features/explore/presentation/screens/service_detail_screen.dart';
import '../../features/explore/presentation/screens/shop_profile_screen.dart';
import '../../features/explore/models/service_models.dart';
import '../../features/bookings/presentation/screens/bookings_screen.dart';
import '../../features/bookings/presentation/screens/book_service_screen.dart';
import '../../features/messages/presentation/screens/messages_screen.dart';
import '../../features/messages/presentation/screens/chat_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/location/presentation/screens/map_picker_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isSignedIn = session != null;
      final path = state.uri.path;

      final isAuthRoute = path == Routes.splash ||
          path == Routes.onboarding ||
          path == Routes.signIn ||
          path == Routes.signUp ||
          path == Routes.otp;

      if (!isSignedIn && !isAuthRoute) return Routes.signIn;
      if (isSignedIn && (path == Routes.signIn || path == Routes.signUp)) return Routes.home;

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionsBuilder: (context, anim, secAnim, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionDuration: const Duration(milliseconds: 700),
          reverseTransitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: Routes.signIn,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SignInScreen(),
          transitionsBuilder: (context, anim, secAnim, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      ),
      GoRoute(
        path: Routes.signUp,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SignUpScreen(),
          transitionsBuilder: (context, anim, secAnim, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      ),
      GoRoute(
        path: Routes.otp,
        builder: (context, state) => OtpScreen(
          destination: state.uri.queryParameters['dest'] ?? '',
          isPhone: state.uri.queryParameters['isPhone'] == 'true',
        ),
      ),
      GoRoute(
        path: Routes.mapPicker,
        builder: (context, state) => const MapPickerScreen(),
      ),
      GoRoute(
        path: Routes.allServices,
        builder: (context, state) {
          final cat = state.uri.queryParameters['category'];
          return AllServicesScreen(initialCategoryId: cat);
        },
      ),
      GoRoute(
        path: Routes.serviceDetail,
        builder: (context, state) {
          final service = state.extra as ServiceItemModel?;
          final serviceId = state.uri.queryParameters['id'];
          return ServiceDetailScreen(
            service: service,
            serviceId: serviceId,
          );
        },
      ),
      GoRoute(
        path: Routes.shopProfile,
        builder: (context, state) {
          final shopId = state.uri.queryParameters['id'] ?? 'voltaic_electricals';
          final shopName = state.uri.queryParameters['name'] ?? 'Voltaic Electricals & Engineering Hub';
          return ShopProfileScreen(
            shopId: shopId,
            shopName: shopName,
          );
        },
      ),
      GoRoute(
        path: Routes.bookService,
        builder: (context, state) {
          final serviceId = state.uri.queryParameters['id'];
          final title = state.uri.queryParameters['title'];
          final category = state.uri.queryParameters['category'];
          final priceStr = state.uri.queryParameters['price'];
          final price = priceStr != null ? int.tryParse(priceStr) : null;
          final technician = state.uri.queryParameters['technician'];
          return BookServiceScreen(
            serviceId: serviceId,
            serviceTitle: title,
            category: category,
            price: price,
            technician: technician,
          );
        },
      ),
      GoRoute(
        path: Routes.chatDetail,
        builder: (context, state) {
          final name = state.uri.queryParameters['name'];
          final service = state.uri.queryParameters['service'];
          final order = state.uri.queryParameters['order'];
          return ChatDetailScreen(
            providerName: name,
            serviceName: service,
            orderId: order,
          );
        },
      ),
      GoRoute(
        path: Routes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ConsumerShell(child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: Routes.explore,
            builder: (context, state) => const ExploreScreen(),
          ),
          GoRoute(
            path: Routes.bookings,
            builder: (context, state) => const BookingsScreen(),
          ),
          GoRoute(
            path: Routes.messages,
            builder: (context, state) => const MessagesScreen(),
          ),
          GoRoute(
            path: Routes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: Routes.settings,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
