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
    final notifications = ref.watch(filteredNotificationsProvider);
    final allNotifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final selectedCategory = ref.watch(selectedNotificationCategoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Top App Bar ───────────────────────────────────────────────
            _TopAppBar(
              unreadCount: unreadCount,
              hasNotifications: allNotifications.isNotEmpty,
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
                    backgroundColor: const Color(0xFF0F172A),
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

            const SizedBox(height: 12),

            // ── Filter Tabs ───────────────────────────────────────────────
            _CategoryFilterTabs(
              selectedCategory: selectedCategory,
              allNotifications: allNotifications,
              onCategorySelected: (cat) {
                HapticFeedback.selectionClick();
                ref.read(selectedNotificationCategoryProvider.notifier).state =
                    cat;
              },
            ),

            const SizedBox(height: 14),

            // ── Notifications Content ────────────────────────────────────
            Expanded(
              child: notifications.isEmpty
                  ? _EmptyNotificationsView(
                      category: selectedCategory,
                      onResetFilter: () {
                        ref
                            .read(selectedNotificationCategoryProvider.notifier)
                            .state = NotificationCategory.all;
                      },
                    )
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
                                content: Text(
                                  'Notification dismissed',
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 13,
                                  ),
                                ),
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 2),
                                action: SnackBarAction(
                                  label: 'OK',
                                  textColor: const Color(0xFF0256F7),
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
    );
  }

  void _showClearAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Clear all notifications?',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        content: const Text(
          'This action cannot be undone. All your current notification history will be removed.',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 14,
            color: Color(0xFF64748B),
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
                color: Color(0xFF64748B),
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
          // Back Button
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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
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
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.arrow_back_ios,
                    size: 16,
                    color: Color(0xFF0F172A),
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
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.4,
                  ),
                ),
                if (unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0256F7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$unreadCount NEW',
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF0256F7).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.done_all_rounded,
                        size: 14,
                        color: Color(0xFF0256F7),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Read all',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0256F7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(width: 6),
            PopupMenuButton<String>(
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: Color(0xFF64748B),
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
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
                          size: 18, color: Color(0xFF0256F7)),
                      SizedBox(width: 10),
                      Text('Mark all as read',
                          style: TextStyle(fontFamily: 'SFPro', fontSize: 13)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'clear',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: Color(0xFFEF4444)),
                      SizedBox(width: 10),
                      Text('Clear all notifications',
                          style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 13,
                              color: Color(0xFFEF4444))),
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

// ── Filter Tabs ───────────────────────────────────────────────────────────────

class _CategoryFilterTabs extends StatelessWidget {
  const _CategoryFilterTabs({
    required this.selectedCategory,
    required this.allNotifications,
    required this.onCategorySelected,
  });

  final NotificationCategory selectedCategory;
  final List<NotificationItem> allNotifications;
  final ValueChanged<NotificationCategory> onCategorySelected;

  int _countFor(NotificationCategory cat) {
    if (cat == NotificationCategory.all) return allNotifications.length;
    return allNotifications.where((n) => n.category == cat).length;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      {'cat': NotificationCategory.all, 'label': 'All'},
      {'cat': NotificationCategory.bookings, 'label': 'Bookings'},
      {'cat': NotificationCategory.offers, 'label': 'Offers'},
      {'cat': NotificationCategory.account, 'label': 'Account'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: tabs.map((tab) {
          final cat = tab['cat'] as NotificationCategory;
          final label = tab['label'] as String;
          final isSelected = selectedCategory == cat;
          final count = _countFor(cat);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onCategorySelected(cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0256F7) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0256F7)
                        : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0256F7).withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF64748B),
                      ),
                    ),
                    if (count > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.22)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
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
          borderRadius: BorderRadius.circular(18),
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
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: !item.isRead
                  ? const Color(0xFF0256F7).withValues(alpha: 0.28)
                  : const Color(0xFFE2E8F0),
              width: !item.isRead ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: !item.isRead
                    ? const Color(0xFF0256F7).withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.025),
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
                              color: const Color(0xFF0F172A),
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
                            fontWeight: FontWeight.w500,
                            color: !item.isRead
                                ? const Color(0xFF0256F7)
                                : const Color(0xFF94A3B8),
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
                        color: Color(0xFF475569),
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
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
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
  const _EmptyNotificationsView({
    required this.category,
    required this.onResetFilter,
  });

  final NotificationCategory category;
  final VoidCallback onResetFilter;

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
                color: const Color(0xFFEFF6FF),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF0256F7).withValues(alpha: 0.15),
                  width: 2,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 40,
                  color: Color(0xFF0256F7),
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
                color: Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category == NotificationCategory.all
                  ? 'You are all caught up! Updates regarding your service bookings, discounts, and accounts will appear here.'
                  : 'No notifications in this filter right now.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            if (category != NotificationCategory.all)
              OutlinedButton(
                onPressed: onResetFilter,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0256F7),
                  side: const BorderSide(color: Color(0xFF0256F7), width: 1.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                ),
                child: const Text(
                  'Show All Notifications',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              )
            else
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
