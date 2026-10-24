import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/routes.dart';

// ── Page data ─────────────────────────────────────────────────────────────────

class _Page {
  const _Page({
    required this.headline,
    required this.subHeadline,
    required this.subtitle,
  });
  final String headline;
  final String subHeadline;
  final String subtitle;
}

const _pages = [
  _Page(
    headline: 'Everything You Need.',
    subHeadline: 'One Place!',
    subtitle: 'Explore, connect, and get the help you need.',
  ),
  _Page(
    headline: 'Trusted Professionals,',
    subHeadline: 'Near You.',
    subtitle:
        'Browse verified partners — electricians, plumbers, cleaners, and more.',
  ),
  _Page(
    headline: 'Track Every Step,',
    subHeadline: 'In Real Time.',
    subtitle:
        'Follow your booking, chat with your partner, and confirm completion securely.',
  ),
];

// ── Screen ─────────────────────────────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _current = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (mounted) context.go(Routes.signIn);
  }

  void _next() {
    if (_current < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _getStarted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLast = _current == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip ────────────────────────────────────────────────────────
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 16),
                child: TextButton(
                  onPressed: _getStarted,
                  child: Text(
                    'Skip',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),

            // ── Page carousel ───────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _current = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _OnboardingPage(
                  page: _pages[i],
                  pageIndex: i,
                  screenWidth: size.width,
                ),
              ),
            ),

            // ── Bottom bar: dots + CTA ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: Row(
                children: [
                  // Dot indicators
                  Row(
                    children: List.generate(_pages.length, (i) {
                      final active = i == _current;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : AppColors.divider,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),

                  const Spacer(),

                  // Get Started / Next pill button
                  _GetStartedButton(
                    label: isLast ? 'Get Started' : 'Next',
                    onTap: _next,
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

// ── Individual page ────────────────────────────────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.page,
    required this.pageIndex,
    required this.screenWidth,
  });

  final _Page page;
  final int pageIndex;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          // ── Card illustration ──────────────────────────────────────────
          Expanded(
            flex: 5,
            child: Center(
              child: _CardIllustration(pageIndex: pageIndex),
            ),
          ),

          // ── Text block ────────────────────────────────────────────────
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Text(
                  page.headline,
                  style: AppTextStyles.displayLarge,
                ),
                Text(
                  page.subHeadline,
                  style: AppTextStyles.displayLarge.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  page.subtitle,
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card stack illustration ────────────────────────────────────────────────────

class _CardIllustration extends StatelessWidget {
  const _CardIllustration({required this.pageIndex});

  final int pageIndex;

  // Each page shows a different amount / stat on the front card
  static const _amounts = ['\$150,000', '\$95,000', '\$55,000'];
  static const _labels = ['Total Balance', 'Monthly Jobs', 'This Week'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Back card (tilted)
          Positioned(
            top: 0,
            child: Transform.rotate(
              angle: -0.08,
              child: _StyledCard(
                color: const Color(0xFF6C63FF),
                width: 220,
                height: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _CardBadge(label: 'Razorpay'),
                    const SizedBox(height: 8),
                    Text(
                      _amounts[(pageIndex + 1) % 3],
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Middle card (slightly tilted)
          Positioned(
            top: 30,
            child: Transform.rotate(
              angle: 0.04,
              child: _StyledCard(
                color: const Color(0xFF1C1C2E),
                width: 230,
                height: 148,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CardBadge(label: 'PayPal'),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _amounts[(pageIndex + 2) % 3],
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Total Balance',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Front card (straight, biggest)
          Positioned(
            bottom: 0,
            child: _StyledCard(
              color: const Color(0xFF1A1A2E),
              width: 250,
              height: 156,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // NexHelp branding on card
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'NexHelp',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: const Color(0xFFB8FF57),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _amounts[pageIndex % 3],
                        style: AppTextStyles.displayLarge.copyWith(
                          color: Colors.white,
                          fontSize: 26,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _labels[pageIndex % 3],
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StyledCard extends StatelessWidget {
  const _StyledCard({
    required this.color,
    required this.width,
    required this.height,
    required this.child,
  });

  final Color color;
  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardBadge extends StatelessWidget {
  const _CardBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySmall.copyWith(
          color: Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Get Started pill button ────────────────────────────────────────────────────

class _GetStartedButton extends StatelessWidget {
  const _GetStartedButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.buttonLarge.copyWith(fontSize: 15),
            ),
            const SizedBox(width: 8),
            // Arrow + dots row matching the Figma button
            Row(
              children: [
                const Icon(Icons.chevron_right, color: Colors.white, size: 18),
                const SizedBox(width: 2),
                ...List.generate(
                  4,
                  (_) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Colors.white54,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
