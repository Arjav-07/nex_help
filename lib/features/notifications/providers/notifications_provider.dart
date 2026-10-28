import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_item.dart';
import '../../../app/router/routes.dart';

final selectedNotificationCategoryProvider =
    StateProvider<NotificationCategory>((ref) => NotificationCategory.all);

class NotificationsNotifier extends StateNotifier<List<NotificationItem>> {
  NotificationsNotifier() : super(_initialNotifications);

  static final List<NotificationItem> _initialNotifications = [
    NotificationItem(
      id: 'notif_1',
      title: 'Provider Arrived at Doorstep!',
      body:
          'Ramesh Patel (Electrician) has arrived for your Switchboard Repair. Share your start PIN: 4892.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      category: NotificationCategory.bookings,
      isRead: false,
      actionLabel: 'Track Booking',
      actionRoute: Routes.bookings,
      icon: Icons.location_on_rounded,
      iconColor: const Color(0xFF0256F7),
      iconBg: const Color(0xFFEFF6FF),
    ),
    NotificationItem(
      id: 'notif_2',
      title: 'Booking Confirmed for Today',
      body:
          'AC Deep Cleaning & Servicing has been scheduled for 4:30 PM with Amit Technicians.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2, minutes: 15)),
      category: NotificationCategory.bookings,
      isRead: false,
      actionLabel: 'View Details',
      actionRoute: Routes.bookings,
      icon: Icons.check_circle_outline_rounded,
      iconColor: const Color(0xFF10B981),
      iconBg: const Color(0xFFECFDF5),
    ),
    NotificationItem(
      id: 'notif_3',
      title: '⚡ Weekend Flash Deal: 25% OFF',
      body:
          'Get your home festival-ready with complete deep cleaning. Apply code FESTIVE25 at checkout.',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      category: NotificationCategory.offers,
      isRead: false,
      actionLabel: 'Claim Offer',
      actionRoute: '${Routes.allServices}?category=cleaning',
      icon: Icons.local_offer_rounded,
      iconColor: const Color(0xFFF59E0B),
      iconBg: const Color(0xFFFFFBEB),
    ),
    NotificationItem(
      id: 'notif_4',
      title: 'Payment Successful (₹450)',
      body:
          'Payment for order #NX-8291 has been confirmed via UPI. Tax invoice is now available.',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      category: NotificationCategory.account,
      isRead: true,
      actionLabel: 'View Receipt',
      actionRoute: Routes.bookings,
      icon: Icons.receipt_long_rounded,
      iconColor: const Color(0xFF8B5CF6),
      iconBg: const Color(0xFFF5F3FF),
    ),
    NotificationItem(
      id: 'notif_5',
      title: 'How was Sunita Beauty Salon?',
      body:
          'Your feedback helps maintain verified high standards for home service professionals.',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
      category: NotificationCategory.bookings,
      isRead: true,
      actionLabel: 'Leave Rating',
      actionRoute: Routes.bookings,
      icon: Icons.star_rate_rounded,
      iconColor: const Color(0xFFF97316),
      iconBg: const Color(0xFFFFF7ED),
    ),
    NotificationItem(
      id: 'notif_6',
      title: 'Security Alert: New Sign-in',
      body:
          'Signed in from iPhone 15 Pro near Surat, Gujarat. If this was not you, please verify your credentials.',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      category: NotificationCategory.account,
      isRead: true,
      actionLabel: 'Review Security',
      actionRoute: Routes.profile,
      icon: Icons.shield_outlined,
      iconColor: const Color(0xFF64748B),
      iconBg: const Color(0xFFF1F5F9),
    ),
  ];

  void markAsRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
  }

  void markAllAsRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }

  void deleteNotification(String id) {
    state = state.where((n) => n.id != id).toList();
  }

  void clearAll() {
    state = [];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationItem>>((ref) {
  return NotificationsNotifier();
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(notificationsProvider);
  return notifs.where((n) => !n.isRead).length;
});

final filteredNotificationsProvider = Provider<List<NotificationItem>>((ref) {
  final notifs = ref.watch(notificationsProvider);
  final category = ref.watch(selectedNotificationCategoryProvider);

  if (category == NotificationCategory.all) {
    return notifs;
  }
  return notifs.where((n) => n.category == category).toList();
});
