import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/routes.dart';

/// Onboarding screen precisely matching the Figma design:
/// - Clean white background
/// - Interactive stacked cards (Purple Razorpay + White PayPal tucked into obsidian pocket)
/// - Smooth spring animation revealing the cards (Splash 1.1 -> Splash 1.2)
/// - Centered headline: "Everything You Need." / "One Place!"
/// - Centered subtitle: "Explore, connect, and get the help you need."
/// - Bottom capsule track with "Get Started" blue button and chevrons
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cardAnimCtrl;
  late final Animation<double> _cardRevealAnim;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    _cardAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _cardRevealAnim = CurvedAnimation(
      parent: _cardAnimCtrl,
      curve: Curves.easeOutBack,
    );

    // Auto-animate cards from tucked (Splash 1.1) to revealed (Splash 1.2)
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _cardAnimCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _cardAnimCtrl.dispose();
    super.dispose();
  }

  Future<void> _onGetStarted() async {
    if (_isNavigating) return;
    _isNavigating = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);

    if (mounted) {
      context.go(Routes.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isShortScreen = size.height < 700;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top flexible spacer
            SizedBox(height: isShortScreen ? 12 : 28),

            // ── Wallet / Cards Graphic ──────────────────────────────────────
            Expanded(
              flex: 11,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    // Tap to toggle card tuck/reveal
                    if (_cardAnimCtrl.isCompleted) {
                      _cardAnimCtrl.reverse();
                    } else {
                      _cardAnimCtrl.forward();
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _cardRevealAnim,
                    builder: (context, _) {
                      return _WalletIllustration(
                        revealProgress: _cardRevealAnim.value,
                      );
                    },
                  ),
                ),
              ),
            ),

            // ── Headline & Subtitle ─────────────────────────────────────────
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Everything You Need.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                        height: 1.15,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const Text(
                      'One Place!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                        height: 1.15,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Explore, connect, and get the help you need.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF6B7280),
                        height: 1.4,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Action Pill Track [ Get Started > > > > ] ────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: _BottomActionTrack(
                onTriggered: _onGetStarted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Wallet Stack Illustration ──────────────────────────────────────────────────

class _WalletIllustration extends StatelessWidget {
  const _WalletIllustration({required this.revealProgress});

  final double revealProgress;

  @override
  Widget build(BuildContext context) {
    const stackWidth = 310.0;
    const stackHeight = 290.0;

    // Card offsets interpolate between Splash 1.1 (tucked) and Splash 1.2 (revealed)
    final purpleTop = Tween<double>(begin: 35.0, end: 0.0).transform(revealProgress);
    final purpleLeft = Tween<double>(begin: 24.0, end: 15.0).transform(revealProgress);
    final purpleAngle = Tween<double>(begin: 0.0, end: -0.04).transform(revealProgress);

    final whiteTop = Tween<double>(begin: 55.0, end: 38.0).transform(revealProgress);
    final whiteLeft = Tween<double>(begin: 14.0, end: 8.0).transform(revealProgress);

    return SizedBox(
      width: stackWidth,
      height: stackHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // ── Layer 1: Back Purple Razorpay Card ────────────────────────────
          Positioned(
            top: purpleTop,
            left: purpleLeft,
            child: Transform.rotate(
              angle: purpleAngle,
              child: const _PurpleRazorpayCard(),
            ),
          ),

          // ── Layer 2: Middle White PayPal Card ─────────────────────────────
          Positioned(
            top: whiteTop,
            left: whiteLeft,
            child: const _WhitePayPalCard(),
          ),

          // ── Layer 3: Front Obsidian Pocket ────────────────────────────────
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _FrontPocket(),
          ),
        ],
      ),
    );
  }
}

// ── Layer 1: Purple Razorpay Card ─────────────────────────────────────────────

class _PurpleRazorpayCard extends StatelessWidget {
  const _PurpleRazorpayCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 276,
      height: 165,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF5E65E8),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5E65E8).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '\$55,000',
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          // Razorpay Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size(14, 14),
                painter: _RazorpayBoltPainter(),
              ),
              const SizedBox(width: 4),
              const Text(
                'Razorpay',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Layer 2: White PayPal Card ────────────────────────────────────────────────

class _WhitePayPalCard extends StatelessWidget {
  const _WhitePayPalCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 294,
      height: 165,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '\$95,000',
            style: TextStyle(
              fontFamily: 'SFPro',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
              letterSpacing: -0.3,
            ),
          ),
          // PayPal Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size(16, 16),
                painter: _PayPalIconPainter(),
              ),
              const SizedBox(width: 4),
              const Text(
                'PayPal',
                style: TextStyle(
                  fontFamily: 'SFPro',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF003087),
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Layer 3: Front Obsidian Pocket ────────────────────────────────────────────

class _FrontPocket extends StatelessWidget {
  const _FrontPocket();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 310,
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFF101014),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Top curved thumb dip/cutout
          CustomPaint(
            size: const Size(310, 180),
            painter: _PocketNotchPainter(),
          ),

          // Top Center Brand Logo (in lime green like Figma)
          Positioned(
            top: 14,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset(
                'assets/images/nexhelp1.png',
                height: 17,
                fit: BoxFit.contain,
                color: const Color(0xFFD4FB47), // Lime accent matching Figma Finera
                errorBuilder: (context, error, stackTrace) => const Text(
                  'NexHelp',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFFD4FB47),
                  ),
                ),
              ),
            ),
          ),

          // Total Balance Info
          Positioned(
            bottom: 24,
            left: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '\$150,000',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Total Balance',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.6),
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Pocket Notch Painter ──────────────────────────────────────────────────────

class _PocketNotchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Subtle highlight on the top lip of the pocket
    final path = Path();
    path.moveTo(24, 0);
    path.lineTo(size.width * 0.34, 0);
    path.quadraticBezierTo(
      size.width * 0.38,
      0,
      size.width * 0.42,
      6,
    );
    path.quadraticBezierTo(
      size.width * 0.5,
      12,
      size.width * 0.58,
      6,
    );
    path.quadraticBezierTo(
      size.width * 0.62,
      0,
      size.width * 0.66,
      0,
    );
    path.lineTo(size.width - 24, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Razorpay Bolt Icon Painter ────────────────────────────────────────────────

class _RazorpayBoltPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.6, 0);
    path.lineTo(size.width * 0.15, size.height * 0.58);
    path.lineTo(size.width * 0.5, size.height * 0.58);
    path.lineTo(size.width * 0.4, size.height);
    path.lineTo(size.width * 0.85, size.height * 0.42);
    path.lineTo(size.width * 0.52, size.height * 0.42);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── PayPal Double-P Icon Painter ──────────────────────────────────────────────

class _PayPalIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final darkBlue = Paint()
      ..color = const Color(0xFF003087)
      ..style = PaintingStyle.fill;

    final lightBlue = Paint()
      ..color = const Color(0xFF0079C1)
      ..style = PaintingStyle.fill;

    // First P (Dark Blue, back)
    final path1 = Path();
    path1.moveTo(size.width * 0.15, 0);
    path1.lineTo(size.width * 0.55, 0);
    path1.cubicTo(size.width * 0.75, 0, size.width * 0.8, size.height * 0.25, size.width * 0.75, size.height * 0.42);
    path1.cubicTo(size.width * 0.7, size.height * 0.55, size.width * 0.55, size.height * 0.58, size.width * 0.4, size.height * 0.58);
    path1.lineTo(size.width * 0.28, size.height * 0.95);
    path1.lineTo(size.width * 0.1, size.height * 0.95);
    path1.close();
    canvas.drawPath(path1, darkBlue);

    // Second P (Light Blue, front)
    final path2 = Path();
    path2.moveTo(size.width * 0.35, size.height * 0.15);
    path2.lineTo(size.width * 0.75, size.height * 0.15);
    path2.cubicTo(size.width * 0.95, size.height * 0.15, size.width * 1.0, size.height * 0.4, size.width * 0.95, size.height * 0.57);
    path2.cubicTo(size.width * 0.9, size.height * 0.7, size.width * 0.75, size.height * 0.73, size.width * 0.6, size.height * 0.73);
    path2.lineTo(size.width * 0.48, size.height);
    path2.lineTo(size.width * 0.3, size.height);
    path2.close();
    canvas.drawPath(path2, lightBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Bottom Action Pill Track [ Get Started > > > > ] ──────────────────────────

class _BottomActionTrack extends StatefulWidget {
  const _BottomActionTrack({
    required this.onTriggered,
  });

  final VoidCallback onTriggered;

  @override
  State<_BottomActionTrack> createState() => _BottomActionTrackState();
}

class _BottomActionTrackState extends State<_BottomActionTrack>
    with TickerProviderStateMixin {
  late final AnimationController _shimmerCtrl;
  late final AnimationController _slideCtrl;

  double _dragOffset = 0.0;
  double _animStartOffset = 0.0;
  double _animTargetOffset = 0.0;
  bool _isTriggered = false;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..addListener(() {
        setState(() {
          _dragOffset = _animStartOffset +
              (_animTargetOffset - _animStartOffset) *
                  Curves.easeOutCubic.transform(_slideCtrl.value);
        });
      });
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    _slideCtrl.dispose();
    super.dispose();
  }

  void _animateToEndAndTrigger(double maxDragOffset) {
    if (_isTriggered) return;
    _isTriggered = true;
    _slideCtrl.stop();
    _animStartOffset = _dragOffset;
    _animTargetOffset = maxDragOffset;
    _slideCtrl.forward(from: 0.0).then((_) {
      if (mounted) {
        HapticFeedback.mediumImpact();
        widget.onTriggered();
      }
    });
  }

  void _animateToStart() {
    if (_isTriggered) return;
    _slideCtrl.stop();
    _animStartOffset = _dragOffset;
    _animTargetOffset = 0.0;
    _slideCtrl.forward(from: 0.0);
  }

  void _onDragStart(DragStartDetails details) {
    if (_isTriggered) return;
    _slideCtrl.stop();
  }

  void _onDragUpdate(DragUpdateDetails details, double maxDragOffset) {
    if (_isTriggered) return;
    final newOffset = (_dragOffset + details.delta.dx).clamp(0.0, maxDragOffset);
    setState(() {
      _dragOffset = newOffset;
    });
    if (newOffset >= maxDragOffset) {
      _animateToEndAndTrigger(maxDragOffset);
    }
  }

  void _onDragEnd(DragEndDetails details, double maxDragOffset) {
    if (_isTriggered) return;
    final progress = maxDragOffset > 0 ? (_dragOffset / maxDragOffset) : 0.0;
    final velocity = details.primaryVelocity ?? 0.0;

    if ((progress >= 0.55 || velocity > 250) && velocity >= -150) {
      _animateToEndAndTrigger(maxDragOffset);
    } else {
      _animateToStart();
    }
  }

  @override
  Widget build(BuildContext context) {
    const trackHeight = 60.0;
    const buttonHeight = 48.0;

    final textScale = MediaQuery.textScalerOf(context);
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Get Started',
        style: TextStyle(
          fontFamily: 'SFPro',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.2,
        ),
      ),
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      textScaler: textScale,
    )..layout();
    final buttonWidth = textPainter.width + 52.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        final maxDragOffset =
            (trackWidth - buttonWidth - 12.0).clamp(0.0, trackWidth);
        final dragProgress =
            maxDragOffset > 0 ? (_dragOffset / maxDragOffset).clamp(0.0, 1.0) : 0.0;
        final chevronFade = (1.0 - (dragProgress * 1.6)).clamp(0.0, 1.0);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _animateToEndAndTrigger(maxDragOffset),
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: (details) =>
              _onDragUpdate(details, maxDragOffset),
          onHorizontalDragEnd: (details) =>
              _onDragEnd(details, maxDragOffset),
          child: Container(
            height: trackHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F0F12),
              borderRadius: BorderRadius.circular(trackHeight / 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Right-hand Chevrons > > > >
                Positioned(
                  right: 28,
                  child: AnimatedBuilder(
                    animation: _shimmerCtrl,
                    builder: (context, _) {
                      if (chevronFade <= 0.0) return const SizedBox.shrink();
                      final t = _shimmerCtrl.value;
                      return Opacity(
                        opacity: chevronFade,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(4, (index) {
                            // Staggered chevron pulse
                            final wave =
                                math.sin((t * 2 * math.pi) - (index * 0.6));
                            final opacity =
                                (0.25 + 0.45 * (wave + 1) / 2).clamp(0.2, 0.85);

                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                              child: Icon(
                                Icons.chevron_right,
                                color: Colors.white.withValues(alpha: opacity),
                                size: 20,
                              ),
                            );
                          }),
                        ),
                      );
                    },
                  ),
                ),

                // Blue "Get Started" Pill Button
                Positioned(
                  left: 6.0 + _dragOffset,
                  child: Container(
                    height: buttonHeight,
                    width: buttonWidth,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E60FF),
                      borderRadius: BorderRadius.circular(buttonHeight / 2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1E60FF).withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Get Started',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
