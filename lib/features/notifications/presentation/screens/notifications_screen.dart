import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../models/notification_item.dart';
import '../../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F2EC),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── Top App Bar ───────────────────────────────────────────────
              _TopAppBar(
                unreadCount: unreadCount,
                hasNotifications: notifications.isNotEmpty,
                onMarkAllRead: () {
                  HapticFeedback.mediumImpact();
                  ref.read(notificationsProvider.notifier).markAllAsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'All notifications marked as read',
                        style: TextStyle(fontFamily: 'SFPro', fontSize: 13),
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFF111827),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                onClearAll: () {
                  HapticFeedback.heavyImpact();
                  _showClearAllDialog(context, ref);
                },
              ),

              const SizedBox(height: 6),

              // ── Notifications Content ────────────────────────────────────
              Expanded(
                child: notifications.isEmpty
                    ? const _EmptyNotificationsView()
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
                        itemCount: notifications.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final notif = notifications[index];
                          return _NotificationCard(
                            key: ValueKey(notif.id),
                            item: notif,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref
                                  .read(notificationsProvider.notifier)
                                  .markAsRead(notif.id);
                              if (notif.actionRoute != null) {
                                context.push(notif.actionRoute!);
                              }
                            },
                            onDismissed: () {
                              HapticFeedback.lightImpact();
                              ref
                                  .read(notificationsProvider.notifier)
                                  .deleteNotification(notif.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Notification dismissed',
                                    style: TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 13,
                                    ),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: const Color(0xFF111827),
                                  duration: const Duration(seconds: 2),
                                  action: SnackBarAction(
                                    label: 'OK',
                                    textColor: const Color(0xFF3882FF),
                                    onPressed: () {},
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Clear all notifications?',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF111827),
          ),
        ),
        content: const Text(
          'This action cannot be undone. All your current notification history will be removed.',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              ref.read(notificationsProvider.notifier).clearAll();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Clear All',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Top App Bar ───────────────────────────────────────────────────────────────

class _TopAppBar extends StatelessWidget {
  const _TopAppBar({
    required this.unreadCount,
    required this.hasNotifications,
    required this.onMarkAllRead,
    required this.onClearAll,
  });

  final int unreadCount;
  final bool hasNotifications;
  final VoidCallback onMarkAllRead;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          // Back Button (Matches 42x42 circular button from Home Screen header)
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(Routes.home);
              }
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Padding(
                  padding: EdgeInsets.only(right: 2),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Title & Badge
          Expanded(
            child: Row(
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                    letterSpacing: -0.4,
                  ),
                ),
                if (unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  
                ],
              ],
            ),
          ),

          // Action Options
          if (hasNotifications) ...[
            if (unreadCount > 0)
              GestureDetector(
                onTap: onMarkAllRead,
                child: Container(
                  height: 38,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: const Color(0xFFE5E7EB),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.done_all_rounded,
                        size: 15,
                        color: Color(0xFF0256F7),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Read all',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0256F7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              elevation: 4,
              shadowColor: Colors.black.withValues(alpha: 0.12),
              color: Colors.white,
              surfaceTintColor: Colors.transparent,
              icon: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: Color(0xFF6B7280),
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
              onSelected: (val) {
                if (val == 'clear') onClearAll();
                if (val == 'read') onMarkAllRead();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'read',
                  child: Row(
                    children: [
                      Icon(Icons.check_rounded,
                          size: 20, color: Color(0xFF0256F7)),
                      SizedBox(width: 10),
                      Text('Mark all as read',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          )),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'clear',
                  child: Row(
                    children: [
                      Image.asset('assets/icons/delete.png', width: 20, height: 20,),
                      const SizedBox(width: 10),
                      const Text('Clear all notifications',
                          style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color.fromARGB(255, 209, 0, 0))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Notification Card ─────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDismissed,
  });

  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: !item.isRead
                  ? const Color(0xFF0256F7).withValues(alpha: 0.32)
                  : const Color(0xFFE5E7EB),
              width: !item.isRead ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: !item.isRead
                    ? const Color(0xFF0256F7).withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.035),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Icon with Circle Background
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        item.icon,
                        size: 22,
                        color: item.iconColor,
                      ),
                    ),
                  ),
                  if (!item.isRead)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0256F7),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 14),

              // Title, Body, Timestamp & Action
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Time Ago
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 14,
                              fontWeight:
                                  !item.isRead ? FontWeight.w800 : FontWeight.w700,
                              color: const Color(0xFF111827),
                              height: 1.25,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.timeAgo,
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: !item.isRead
                                ? const Color(0xFF0256F7)
                                : const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Description Body
                    Text(
                      item.body,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF6B7280),
                        height: 1.35,
                      ),
                    ),

                    if (item.actionLabel != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(21),
                              border: Border.all(
                                color: const Color(0xFF0256F7).withValues(alpha: 0.12),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item.actionLabel!,
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0256F7),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 10,
                                  color: Color(0xFF0256F7),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyNotificationsView extends StatelessWidget {
  const _EmptyNotificationsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 38,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Notifications',
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You are all caught up! Updates regarding your service bookings, discounts, and accounts will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF6B7280),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push(Routes.allServices);
              },
              icon: const Icon(Icons.explore_outlined, size: 16),
              label: const Text(
                'Explore Services',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0256F7),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
