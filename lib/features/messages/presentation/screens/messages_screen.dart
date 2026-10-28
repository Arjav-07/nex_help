import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:consumer_app/app/router/routes.dart';

class _ChatItem {
  final String id;
  final String name;
  final String? role;
  final bool isVerified;
  final String avatarUrl;
  final String? initials;
  final bool isOnline;
  final String time;
  final String serviceTag;
  final Color tagColor;
  final Color tagTextColor;
  final String lastMessage;
  final bool isTyping;
  final int unreadCount;
  final String category;

  const _ChatItem({
    required this.id,
    required this.name,
    this.role,
    this.isVerified = false,
    required this.avatarUrl,
    this.initials,
    this.isOnline = false,
    required this.time,
    required this.serviceTag,
    required this.tagColor,
    required this.tagTextColor,
    required this.lastMessage,
    this.isTyping = false,
    this.unreadCount = 0,
    required this.category,
  });
}

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All (5)';

  final List<_ChatItem> _allChats = const [
    _ChatItem(
      id: 'rajesh_kumar',
      name: 'Rajesh Kumar',
      isVerified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1544717305-2782549b5136?w=200&auto=format&fit=crop',
      isOnline: true,
      time: '10:34 AM',
      serviceTag: '⚡ Wiring Work (#HM-2024-8841)',
      tagColor: Color(0xFFEEF2FF),
      tagTextColor: Color(0xFF3730A3),
      lastMessage: "I'm reviewing your electrical board |",
      unreadCount: 2,
      category: 'electricians',
    ),
    _ChatItem(
      id: 'r_sharma',
      name: 'R. Sharma',
      role: 'Senior Electrician',
      isVerified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop',
      isOnline: true,
      time: '9:15 AM',
      serviceTag: 'Distribution MCB Setup',
      tagColor: Color(0xFFF1F5F9),
      tagTextColor: Color(0xFF475569),
      lastMessage: '✓ Sure, I can inspect the distribution MCB at...',
      unreadCount: 0,
      category: 'electricians',
    ),
    _ChatItem(
      id: 'cleanpro_surat',
      name: 'CleanPro Services Surat',
      isVerified: true,
      avatarUrl:
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=200&auto=format&fit=crop',
      isOnline: true,
      time: 'Yesterday',
      serviceTag: '🧹 Deep Bathroom Cleaning',
      tagColor: Color(0xFFDCFCE7),
      tagTextColor: Color(0xFF15803D),
      lastMessage: 'typing •••',
      isTyping: true,
      unreadCount: 1,
      category: 'cleaners',
    ),
    _ChatItem(
      id: 'amit_patel',
      name: 'Amit Patel',
      role: 'Painter Pro',
      avatarUrl: '',
      initials: 'AP',
      time: '16 Sep',
      serviceTag: 'Waterproof Wall Primer',
      tagColor: Color(0xFFF1F5F9),
      tagTextColor: Color(0xFF475569),
      lastMessage: '✓ Thank you for rating 5 stars! Let us know if you...',
      unreadCount: 0,
      category: 'painters',
    ),
    _ChatItem(
      id: 'kailash_plumbing',
      name: 'Kailash Water Motor',
      role: 'Pump Specialist',
      avatarUrl:
          'https://images.unsplash.com/photo-1504148455328-c376907d081c?w=200&auto=format&fit=crop',
      time: '12 Sep',
      serviceTag: 'Submersible Pump Overhaul',
      tagColor: Color(0xFFEFF6FF),
      tagTextColor: Color(0xFF2563EB),
      lastMessage: '✓ Completed job report generated. Invoice attached.',
      unreadCount: 0,
      category: 'plumbers',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Filter chats based on query and filter chip
    List<_ChatItem> filtered = _allChats.where((chat) {
      if (_searchQuery.isNotEmpty) {
        final matches = chat.name.toLowerCase().contains(_searchQuery) ||
            chat.serviceTag.toLowerCase().contains(_searchQuery) ||
            chat.lastMessage.toLowerCase().contains(_searchQuery);
        if (!matches) return false;
      }

      if (_selectedFilter == 'Unread (2)') {
        if (chat.unreadCount == 0) return false;
      } else if (_selectedFilter == '⚡ Electricians') {
        if (chat.category != 'electricians') return false;
      } else if (_selectedFilter == '🧹 Cleaners') {
        if (chat.category != 'cleaners') return false;
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── 1. Top Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Messages',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Chat with assigned service pros & support',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            // Filter Icon Button
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                size: 18,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // New Message / Compose Button
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                context.push(Routes.chatDetail);
                              },
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3730A3),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.edit_square,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Search Bar
                    Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            size: 20,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 13.5,
                                color: Color(0xFF0F172A),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Search names, services or chats...',
                                hintStyle: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 13,
                                  color: Color(0xFF94A3B8),
                                ),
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
                          if (_searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: () => _searchCtrl.clear(),
                              child: const Icon(
                                Icons.cancel,
                                size: 18,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter Chips Row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('All (5)'),
                          _buildFilterChip('Unread (2)'),
                          _buildFilterChip('⚡ Electricians'),
                          _buildFilterChip('🧹 Cleaners'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── 2. Live Ongoing Service Banner (Matches Figma) ──────
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Row(
                        children: [
                          // Scooter / Delivery Icon
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xFFDCFCE7),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.two_wheeler_rounded,
                              size: 20,
                              color: Color(0xFF15803D),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Text(
                                      'PRO ON THE WAY',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF15803D),
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      '• Arrival ~ 11:05 AM',
                                      style: TextStyle(
                                        fontFamily: 'SFPro',
                                        fontSize: 10.5,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Rajesh Kumar is 2.4 km away from you',
                                  style: TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Live Chat Button
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              context.push(Routes.chatDetail);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3730A3),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text(
                                'Live Chat',
                                style: TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── 3. Chat List ───────────────────────────────────────────────
            if (filtered.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 40,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No messages found for "$_searchQuery"',
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final chat = filtered[index];
                    return _buildChatTile(chat);
                  },
                  childCount: filtered.length,
                ),
              ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedFilter = label);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3730A3) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF3730A3) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildChatTile(_ChatItem chat) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push(Routes.chatDetail);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar with online status
            Stack(
              children: [
                if (chat.avatarUrl.isNotEmpty)
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(chat.avatarUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEEF2FF),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      chat.initials ?? 'SP',
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                if (chat.isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Chat Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            chat.name,
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (chat.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 13,
                              color: Color(0xFF2563EB),
                            ),
                          ],
                          if (chat.role != null) ...[
                            const SizedBox(width: 4),
                            Text(
                              '• ${chat.role}',
                              style: const TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        chat.time,
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 11,
                          fontWeight: chat.unreadCount > 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: chat.unreadCount > 0
                              ? const Color(0xFF3730A3)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Service Pill Tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: chat.tagColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      chat.serviceTag,
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: chat.tagTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Last message snippet & unread count badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 12.5,
                            fontWeight: chat.unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: chat.isTyping
                                ? const Color(0xFF059669)
                                : (chat.unreadCount > 0
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFF64748B)),
                          ),
                        ),
                      ),
                      if (chat.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFF3730A3),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${chat.unreadCount}',
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
