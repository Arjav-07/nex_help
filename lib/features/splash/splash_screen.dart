import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../app/router/routes.dart';

/// Splash screen — blue gradient with NexHelp logo.
///
/// Full-screen blue gradient, white wordmark, dot-grid texture at the bottom.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _enterFade;
  late final Animation<Offset> _enterSlide;
  late final Animation<double> _enterScale;

  late final AnimationController _zoomInCtrl;
  late final Animation<double> _zoomInScale;
  late final Animation<double> _zoomInFade;

  @override
  void initState() {
    super.initState();

    // Force light status-bar icons on the blue bg
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _enterFade = CurvedAnimation(
      parent: _enterCtrl,
      curve: Curves.easeOut,
    );

    _enterSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _enterCtrl,
      curve: Curves.easeOutCubic,
    ));

    _enterScale = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _enterCtrl,
      curve: Curves.easeOutCubic,
    ));

    // Logo zooms IN (scales up towards user/screen and fades out)
    _zoomInCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _zoomInScale = Tween<double>(
      begin: 1.0,
      end: 3.5,
    ).animate(CurvedAnimation(
      parent: _zoomInCtrl,
      curve: Curves.easeInOutCubic,
    ));

    _zoomInFade = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _zoomInCtrl,
      curve: const Interval(0.25, 1.0, curve: Curves.easeIn),
    ));

    _runAnimationSequence();
  }

  Future<void> _runAnimationSequence() async {
    // 1. Play entrance animation
    await _enterCtrl.forward();

    // 2. Brief display pause
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    // 3. Play zoom-in animation (only logo zooms in)
    await _zoomInCtrl.forward();
    if (!mounted) return;

    // 4. Navigate to onboarding (which slides in slowly from right side)
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      context.go(Routes.home);
    } else {
      context.go(Routes.onboarding);
    }
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _zoomInCtrl.dispose();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0056F7),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0056F7), Color(0xFF024FE6)],
          ),
        ),
        child: Stack(
          children: [
            // ── Dot-grid texture image from assets ───────────────────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Image.asset(
                'assets/icons/splash backgorund dots.png',
                width: double.infinity,
                fit: BoxFit.fitWidth,
                alignment: Alignment.bottomCenter,
              ),
            ),

            // ── Centred logo & subtitle ───────────────────────────────────
            Center(
              child: FadeTransition(
                opacity: _zoomInFade,
                child: ScaleTransition(
                  scale: _zoomInScale,
                  child: SlideTransition(
                    position: _enterSlide,
                    child: FadeTransition(
                      opacity: _enterFade,
                      child: ScaleTransition(
                        scale: _enterScale,
                        child: const _NexHelpLogo(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── NexHelp logo asset image & subtitle ──────────────────────────────────────

class _NexHelpLogo extends StatelessWidget {
  const _NexHelpLogo();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/nexhelp1.png',
          width: 230,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 10),
        const Text(
          'Your Trusted Service Provider',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.15,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
